## v2.7 how near a sealed order is: a bar in ink on the parchment, a notch for every step when there are few, and
## the share filling toward `value` (it moves there, so a round's gains read as a gain). The war lane.
extends Control

const Style := preload("res://game/core/style.gd")

var value := 0.0 ## where it's going (0..1)
var shown := 0.0 ## where it is
var steps := 0 ## notches (0: none)
var ink := Color(0.5, 0.12, 0.07)
var flash := 0.0 ## 1 at a change, fading: the bar glows


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(0, 12)


func set_to(v: float, n: int, now: bool = false) -> void:
	v = clampf(v, 0.0, 1.0)
	if not is_equal_approx(v, value) and not now:
		flash = 1.0
	value = v
	steps = n
	if now:
		shown = v
	queue_redraw()


func _process(delta: float) -> void:
	var moving: bool = not is_equal_approx(shown, value)
	if moving:
		shown = move_toward(shown, value, delta * 0.9)
	if flash > 0.0:
		flash = maxf(0.0, flash - delta * 1.2)
	if moving or flash > 0.0:
		queue_redraw()


func _draw() -> void:
	var r := Rect2(Vector2(0, (size.y - 10.0) * 0.5), Vector2(size.x, 10.0))
	draw_style_box(Style.flat(Color(0.14, 0.09, 0.05, 0.22), Color(0.14, 0.09, 0.05, 0.55), 1, 4, 0), r)
	if shown > 0.0:
		var f := Rect2(r.position + Vector2(1, 1), Vector2(maxf(4.0, (r.size.x - 2.0) * shown), r.size.y - 2.0))
		draw_style_box(Style.flat(ink.lerp(Style.GOLD, flash * 0.7), Color(0, 0, 0, 0), 0, 3, 0), f)
	if steps > 1 and steps <= 16:
		for i in range(1, steps):
			var x: float = r.position.x + r.size.x * float(i) / float(steps)
			draw_line(Vector2(x, r.position.y + 2.0), Vector2(x, r.end.y - 2.0), Color(0.93, 0.87, 0.74, 0.7), 1.0)
