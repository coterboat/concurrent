## Player preferences, saved to user://settings.cfg. Autoload "Settings".
extends Node

const PATH := "user://settings.cfg"
const WindowFit := preload("res://game/core/window_fit.gd")
## v2.5: the largest text the screens hold. The UI is laid out in 1440×900 and the text size shrinks
## that canvas: "Extra large" (1.3) left 1108×692, and the war's own bar ran off the foot of the screen
## with the ORDERS dial and the advisor's buttons, as did How to Play's and the settings' buttons.
## "Large" (1.15) leaves 1252×783, which every screen fits. A saved 1.3 reads as Large.
const UI_SCALE_MAX := 1.15

signal changed

var data := {
	"music": 0.55,
	"sfx": 0.8,
	"ambience": 0.35,
	"voices": 0.9,
	"battles": "mine", ## mine | all | off — when to open the battle scene
	"roll_yourself": true, ## wait for ROLL in your own battles
	"map_view": 0,
	"speed": "normal", ## slow | normal | fast
	"tips": true,
	"fullscreen": false,
	"ui_scale": 1.0,
	"ceilings": true,
	"open_doors": true, ## v2.9 (pitch 1): the faint arrows of a walk-in your orders leave room for
	"last_setup": {},
	"seen_tutorial": false,
	"commander_voices": "new", ## new (v1.3/1.4 second take, the default since v1.4) | classic
	"deal": "random", ## (v1.4–1.7) how new games handed out the lands; v1.8 moved it into the setup screen's Rules
	"dice_help_seen": 0, ## the battlefield opens "How a throw is scored" by itself the first two times
	"stance": "judgment",
	"calls_seen": 0,
	"battle_land": true, ## v2.0: battles fought on the map's own land in 3D (false: the painted field)
	"map_land": true, ## v2.0: the board stands on the map's own land in 3D (false: the chart); L in the game
	"motion": "all", ## v1.9: all (cutscenes and living paintings) | paintings (no cutscenes) | off (stills)
	"living": "full", ## v2.11: the living pictures (living_picture.gd): full | gentle | films (v1.9's loops instead) | still
	"shields": "ranked", ## v2.4: how a garrison's shield shows its depth: ranked (Alex's pick) | number | chevrons (map_board.gd)
	"gazette": true, ## v2.9g: a broadsheet's front page over the report after a round with a big moment (gazette_page.gd)
	"land_quality": -1, ## v2.5: the step the land's watchdog settled on, on this machine; -1 not yet (land.gd)
}


var ui_scale_kept := false ## v2.5: a text size was saved: the player's, or the one their screen was given at the first launch


func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK:
		for k in data.keys():
			if cfg.has_section_key("prefs", k):
				data[k] = cfg.get_value("prefs", k)
		ui_scale_kept = cfg.has_section_key("prefs", "ui_scale")
	data["ui_scale"] = clampf(float(data["ui_scale"]), 1.0, UI_SCALE_MAX)
	apply()


func get_value(key: String, fallback: Variant = null) -> Variant:
	return data.get(key, fallback)


func remember(key: String, value: Variant) -> void:
	## a quiet preference (a counter, the last standing order): saved, nothing re-applied
	data[key] = value
	save()


func set_value(key: String, value: Variant) -> void:
	data[key] = value
	save()
	apply()
	changed.emit()


var persist := true ## probes and tests turn this off so they never touch the player's prefs


func save() -> void:
	if not persist:
		return
	var cfg := ConfigFile.new()
	for k in data.keys():
		cfg.set_value("prefs", k, data[k])
	cfg.save(PATH)


func apply() -> void:
	var win := get_window()
	if win == null:
		return
	var want_full: bool = bool(data["fullscreen"])
	var is_full: bool = win.mode == Window.MODE_FULLSCREEN or win.mode == Window.MODE_EXCLUSIVE_FULLSCREEN
	if want_full != is_full and not DisplayServer.get_name().begins_with("headless"):
		win.mode = Window.MODE_FULLSCREEN if want_full else Window.MODE_WINDOWED
		if not want_full and OS.get_name() != "macOS":
			WindowFit.apply(win, false) ## v2.5: out of fullscreen, a window the screen holds (maximized on a small one)
	win.content_scale_factor = clampf(float(data["ui_scale"]), 1.0, UI_SCALE_MAX)
	var audio := get_node_or_null("/root/Audio")
	if audio:
		audio.apply_volumes()


func battle_delay() -> float:
	## Seconds per cinema beat.
	match str(data["speed"]):
		"slow":
			return 2.4
		"fast":
			return 0.75
		_:
			return 1.4
