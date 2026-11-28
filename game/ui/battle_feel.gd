## v2.8 (first): the feel of a battle, picture and sound. Every exchange lands, in three beats:
##   anticipation: a throw that can end the battle holds its breath (the field dims a touch, a drum rolls under the dice)
##   impact: each man who falls is a hit you feel (the field shakes, a flash, the volley's sound layered by the men firing,
##           the number pops)
##   aftermath: the smoke drifts off the field; the result is heard from the player's side (his men cheer, or groan),
##           and a capital taken has its sting
## All of it scales with the stakes (feel_rules.gd): three against two is quick and light, a capital's last stand gets
## the full treatment. Nothing here waits: every beat rides on a timer the battle already had, so a battle is exactly as
## long as before (probe v28f measures it). Films set to Still paintings (`motion` off) keep the sound and the numbers'
## colour, and nothing shakes, flashes or drifts; Living paintings only shakes at 60%.
## Picture and sound only: nothing here reads or changes an outcome.
extends Control

const Rules := preload("res://game/ui/feel_rules.gd")

var enabled := true ## probe v28f turns it off to time the battle as it was
var power := 1.0 ## strength(motion), read as each battle opens
var said: Array = [] ## what it did, for probes: {beat, stakes, ...}

var _rng := RandomNumberGenerator.new() ## its own dice for the shake and the smoke (the game's are the dice table's)
var _flash: ColorRect
var _dim: ColorRect
var _smoke: Control
var _puffs: Array = [] ## {pos, vel, r, t, life, a}
var _soft: GradientTexture2D
var _shaken: Array = [] ## [Control, base position]
var _shake_t := 0.0 ## seconds of the shake left
var _shake_dur := 0.0
var _shake_amp := 0.0 ## its throw at the start, falling away to nothing
var _land_field: Control ## the land's own camera shake (diorama.shake) when the battle is on the land
var _wavers := {} ## Label -> 0..1: a count that trembles while its line is nearly spent
var _waver_base := {} ## Label -> its resting x
var _roll_ms := -100000 ## the last drum roll (the theater's own "ONE MAN LEFT" counts)
var sky_kind := "" ## v2.8: the weather over this battle (storm | mud | snow, engine/weather.gd), "" for a clear sky
var _sky: Control ## its rain or snow, drawn over the field
var _sky_tint: ColorRect
var _drops: Array = [] ## [Vector2 pos, float speed, float len]
var _bolt_t := 0.0 ## a storm's next lightning, in seconds


## ---------------------------------------------------------------- built once, with the theater

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rng.seed = 28
	_dim = ColorRect.new()
	_dim.color = Color(0, 0, 0, 0)
	_dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dim)
	_smoke = Control.new()
	_smoke.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_smoke.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_smoke.draw.connect(_draw_smoke)
	add_child(_smoke)
	_sky_tint = ColorRect.new()
	_sky_tint.color = Color(0, 0, 0, 0)
	_sky_tint.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_sky_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_sky_tint)
	_sky = Control.new()
	_sky.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sky.draw.connect(_draw_sky)
	add_child(_sky)
	_flash = ColorRect.new()
	_flash.color = Color(1.0, 0.86, 0.62, 0.0)
	_flash.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_flash.material = add
	add_child(_flash)
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	_soft = GradientTexture2D.new()
	_soft.gradient = g
	_soft.fill = GradientTexture2D.FILL_RADIAL
	_soft.fill_from = Vector2(0.5, 0.5)
	_soft.fill_to = Vector2(1.0, 0.5)
	_soft.width = 64
	_soft.height = 64


func begin(shaken: Array, land_field: Control) -> void:
	## a battle opens: what shakes (the painted field and its ground), and the land's camera when it's on the land
	power = Rules.strength(str(Settings.get_value("motion", "all")))
	said = []
	settle()
	_shaken = []
	for c in shaken:
		if c is Control:
			_shaken.append([c, (c as Control).position])
	_land_field = land_field


func settle() -> void:
	## everything back at rest (a battle closes, is skipped, or the next one opens)
	_shake_t = 0.0
	for e in _shaken:
		if is_instance_valid(e[0]):
			(e[0] as Control).position = e[1]
	_puffs = []
	_smoke.queue_redraw()
	_flash.color.a = 0.0
	_dim.color.a = 0.0
	for l in _wavers.keys():
		if is_instance_valid(l):
			(l as Label).position.x = float(_waver_base.get(l, (l as Label).position.x))
			(l as Label).self_modulate = Color.WHITE
	_wavers = {}
	_waver_base = {}
	sky("")


## ---------------------------------------------------------------- the beats

func anticipate(s: float) -> void:
	## a throw that can end it: the field dims a touch while the dice are in the air, and a drum rolls under them
	if not enabled:
		return
	said.append({"beat": "anticipate", "stakes": s})
	if power > 0.0:
		var tw := create_tween()
		tw.tween_property(_dim, "color:a", 0.1 + 0.16 * s, 0.25)
	if Time.get_ticks_msec() - _roll_ms > 2500:
		_roll_ms = Time.get_ticks_msec()
		if Audio.has_sfx("roll_deciding"):
			Audio.sfx("roll_deciding", -7.0 + 4.0 * s, 0.03)
		else:
			Audio.sfx("drumroll", -10.0 + 3.0 * s, 0.03)


func rolled() -> void:
	## the theater's own drum (ONE MAN LEFT) just rolled: the next throw's doesn't stack on it
	_roll_ms = Time.get_ticks_msec()


func volley(men: int) -> void:
	## a throw's dice are down: its volley is heard by the men firing in it (once a throw, under the first duel's sound)
	if not enabled:
		return
	var ls: Array = Rules.layers(men)
	said.append({"beat": "volley", "men": men, "layers": ls.size()})
	for k in ls.size():
		var l: Array = ls[k]
		if k == 0:
			Audio.sfx(str(l[0]), float(l[1]), 0.05)
		else:
			var snd: String = str(l[0])
			var db: float = float(l[1])
			get_tree().create_timer(0.06 * k).timeout.connect(func(): Audio.sfx(snd, db, 0.04))


func impact(s: float, last: bool) -> void:
	## a man falls: the field takes the hit (the killing blow of a battle hits hardest)
	if not enabled:
		return
	var hit: float = minf(1.0, s + (0.25 if last else 0.0))
	said.append({"beat": "impact", "stakes": hit, "last": last, "shake": Rules.shake_px(hit, power), "flash": Rules.flash_alpha(hit, power)})
	var tw := create_tween()
	tw.tween_property(_dim, "color:a", 0.0, 0.12) ## the held breath lets go
	_shake(Rules.shake_px(hit, power), 0.18 + 0.22 * hit)
	var fa: float = Rules.flash_alpha(hit, power)
	if fa > 0.0:
		_flash.color.a = fa
		create_tween().tween_property(_flash, "color:a", 0.0, 0.16 + 0.3 * hit)
	if hit >= 0.2 and power > 0.0:
		var n: int = 1 + int(hit * 3.0)
		for i in n:
			_puff(hit)
	if last and hit >= 0.5:
		Audio.sfx("drum_boom", -10.0 + 5.0 * hit, 0.03)


func pop(l: Label, s: float, col: Color = Color(1.0, 0.82, 0.55)) -> void:
	## a number that changes jumps out: bigger with the stakes (under still paintings, it lights without moving)
	if not enabled or l == null:
		return
	l.pivot_offset = l.size * 0.5
	l.self_modulate = col
	var tw := create_tween().set_parallel(true)
	tw.tween_property(l, "self_modulate", Color.WHITE if not _wavers.has(l) else _waver_tint(l), 0.35)
	if power > 0.0:
		l.scale = Vector2.ONE * (1.0 + (0.12 + 0.3 * s) * minf(1.0, power * 1.4))
		tw.tween_property(l, "scale", Vector2.ONE, 0.22 + 0.1 * s).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func waver(l: Label, on: bool) -> void:
	## a count whose line is nearly spent trembles, and goes pale
	if not enabled or l == null:
		return
	if on and not _wavers.has(l):
		_wavers[l] = 1.0
		_waver_base[l] = l.position.x
		l.self_modulate = _waver_tint(l)
		said.append({"beat": "waver", "label": str(l.name)})
	elif not on and _wavers.has(l):
		l.position.x = float(_waver_base.get(l, l.position.x))
		_wavers.erase(l)
		_waver_base.erase(l)
		l.self_modulate = Color.WHITE


func wavering(l: Label) -> bool:
	return _wavers.has(l)


func _waver_tint(_l: Label) -> Color:
	return Color(1.0, 0.72, 0.68)


func aftermath(s: float, heard: String) -> void:
	## the battle is decided: the smoke drifts off, and its end is heard from the player's side
	## heard: "cheer" (his men won: the theater's own cheer), "groan" (his men lost), "" (not his battle)
	if not enabled:
		return
	said.append({"beat": "aftermath", "stakes": s, "heard": heard})
	_dim.color.a = 0.0
	if power > 0.0:
		for i in 2 + int(s * 4.0):
			_puff(maxf(0.3, s))
	if heard == "groan":
		if Audio.has_sfx("groan"):
			get_tree().create_timer(0.3).timeout.connect(func(): Audio.sfx("groan", -5.0 + 3.0 * s, 0.04))


func sting(capital: String) -> void:
	## a capital taken on the field: its sting, the hardest shake and a long fire-lit flash (the report's bell,
	## capital_fall, tolls after the battle closes)
	if not enabled:
		return
	said.append({"beat": "sting", "capital": capital})
	if Audio.has_sfx("capital_sting"):
		Audio.sfx("capital_sting", -3.0, 0.0)
	else:
		Audio.sfx("cannon_big", -3.0, 0.02)
		get_tree().create_timer(0.08).timeout.connect(func(): Audio.sfx("drum_boom", -3.0, 0.02))
	_shake(Rules.shake_px(1.0, power), 0.55)
	var fa: float = Rules.flash_alpha(1.0, power)
	if fa > 0.0:
		_flash.color = Color(1.0, 0.62, 0.32, fa)
		var tw := create_tween()
		tw.tween_property(_flash, "color:a", 0.0, 0.9)
		tw.tween_callback(func(): _flash.color = Color(1.0, 0.86, 0.62, 0.0))


func sky(kind: String) -> void:
	## v2.8: a battle fought under the round's weather looks it: a storm's driving rain and its lightning, mud's
	## steady rain under a brown sky, snow drifting down. Still paintings keeps the sky's colour, and nothing falls
	sky_kind = kind if enabled else ""
	_drops = []
	_bolt_t = 2.0
	var tints := {"storm": Color(0.1, 0.13, 0.2, 0.3), "mud": Color(0.22, 0.18, 0.12, 0.16), "snow": Color(0.86, 0.9, 1.0, 0.14)}
	_sky_tint.color = tints.get(sky_kind, Color(0, 0, 0, 0))
	if sky_kind != "":
		said.append({"beat": "sky", "kind": sky_kind})
	if sky_kind != "" and power > 0.0:
		var n: int = {"storm": 140, "mud": 70, "snow": 90}.get(sky_kind, 0)
		for i in n:
			_drops.append([Vector2(_rng.randf() * maxf(1.0, size.x), _rng.randf() * maxf(1.0, size.y)), _rng.randf_range(0.7, 1.3), _rng.randf_range(0.6, 1.4)])
	_sky.queue_redraw()


func drops() -> int:
	return _drops.size()


## ---------------------------------------------------------------- the moving parts

func _shake(px: float, dur: float) -> void:
	if px <= 0.0:
		return
	if px >= _shake_amp * (_shake_t / maxf(0.01, _shake_dur)): ## a harder hit takes over; a softer one rides on it
		_shake_amp = px
		_shake_t = dur
		_shake_dur = dur
	if _land_field != null and is_instance_valid(_land_field) and _land_field.visible and _land_field.get("dio") != null:
		var dio: Node = _land_field.get("dio")
		dio.set("shake", maxf(float(dio.get("shake")), clampf(px / Rules.SHAKE_PX, 0.0, 1.0) * 0.8))


func _puff(s: float) -> void:
	var w: float = size.x
	var h: float = size.y
	_puffs.append({"pos": Vector2(w * _rng.randf_range(0.25, 0.75), h * _rng.randf_range(0.42, 0.62)),
		"vel": Vector2(_rng.randf_range(10.0, 34.0), _rng.randf_range(-12.0, -4.0)),
		"r": _rng.randf_range(60.0, 120.0) * (0.7 + s), "t": 0.0, "life": 1.8 + 1.6 * s, "a": 0.1 + 0.16 * s})
	if _puffs.size() > 24:
		_puffs.pop_front()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if _shake_t > 0.0:
		_shake_t = maxf(0.0, _shake_t - delta)
		var amp: float = _shake_amp * (_shake_t / maxf(0.01, _shake_dur)) ## falls away as it runs out
		if _shake_t <= 0.0:
			_shake_amp = 0.0
		var off := Vector2(_rng.randf_range(-amp, amp), _rng.randf_range(-amp, amp) * 0.6)
		for e in _shaken:
			if is_instance_valid(e[0]):
				(e[0] as Control).position = (e[1] as Vector2) + (off if _shake_t > 0.0 else Vector2.ZERO)
	if not _wavers.is_empty():
		var t: float = Time.get_ticks_msec() / 1000.0
		for l in _wavers.keys():
			if not is_instance_valid(l):
				_wavers.erase(l)
				continue
			(l as Label).position.x = float(_waver_base[l]) + sin(t * 23.0) * 2.2 * maxf(0.35, power) * float(_wavers[l])
	if not _drops.is_empty():
		var w: float = maxf(1.0, size.x)
		var h: float = maxf(1.0, size.y)
		var t2: float = Time.get_ticks_msec() / 1000.0
		for d in _drops:
			var v: Vector2
			match sky_kind:
				"storm":
					v = Vector2(-260.0, 1100.0)
				"mud":
					v = Vector2(-60.0, 760.0)
				_:
					v = Vector2(sin(t2 * 0.8 + (d[0] as Vector2).y * 0.01) * 30.0, 70.0)
			d[0] = (d[0] as Vector2) + v * float(d[1]) * delta
			if (d[0] as Vector2).y > h:
				d[0] = Vector2(_rng.randf() * (w + 200.0), -10.0)
			elif (d[0] as Vector2).x < -40.0:
				d[0] = Vector2(w + 20.0, (d[0] as Vector2).y)
		_sky.queue_redraw()
		if sky_kind == "storm":
			_bolt_t -= delta
			if _bolt_t <= 0.0:
				_bolt_t = _rng.randf_range(4.0, 8.0)
				_flash.color = Color(0.75, 0.85, 1.0, 0.22 * minf(1.0, power * 1.4))
				var tw := create_tween()
				tw.tween_property(_flash, "color:a", 0.0, 0.35)
				tw.tween_callback(func(): _flash.color = Color(1.0, 0.86, 0.62, 0.0))
				get_tree().create_timer(_rng.randf_range(0.6, 1.4)).timeout.connect(func(): Audio.sfx("far_cannon", -14.0, 0.2))
	if not _puffs.is_empty():
		for p in _puffs:
			p["t"] = float(p["t"]) + delta
			p["pos"] = (p["pos"] as Vector2) + (p["vel"] as Vector2) * delta
		_puffs = _puffs.filter(func(p): return float(p["t"]) < float(p["life"]))
		_smoke.queue_redraw()


func _draw_sky() -> void:
	for d in _drops:
		var pos: Vector2 = d[0]
		match sky_kind:
			"storm":
				_sky.draw_line(pos, pos + Vector2(-7.0, 28.0) * float(d[2]), Color(0.78, 0.84, 0.95, 0.42), 1.4)
			"mud":
				_sky.draw_line(pos, pos + Vector2(-2.0, 20.0) * float(d[2]), Color(0.75, 0.75, 0.72, 0.32), 1.1)
			_:
				_sky.draw_circle(pos, 1.6 + 1.4 * float(d[2]), Color(1, 1, 1, 0.75))


func _draw_smoke() -> void:
	for p in _puffs:
		var t: float = float(p["t"]) / float(p["life"])
		var a: float = float(p["a"]) * clampf(t * 5.0, 0.0, 1.0) * (1.0 - t)
		var r: float = float(p["r"]) * (0.7 + 0.6 * t)
		_smoke.draw_texture_rect(_soft, Rect2((p["pos"] as Vector2) - Vector2(r, r * 0.6), Vector2(r * 2.0, r * 1.2)), false, Color(0.82, 0.8, 0.76, a))
