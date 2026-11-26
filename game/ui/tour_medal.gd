## v2.7 a posting's medal, drawn in code (the game is whole without a picture of it): a struck disc
## on a ribbon. Bronze, silver, gold, or the empty ring of one not yet won.
##   var m := TourMedal.new(); m.medal = "silver"            a Control of its own
##   TourMedal.paint(self, centre, radius, "gold")           or drawn on any CanvasItem
extends Control

const Style := preload("res://game/core/style.gd")

const METAL := {
	"bronze": [Color(0.80, 0.50, 0.26), Color(0.52, 0.29, 0.12), Color(0.96, 0.74, 0.50)],
	"silver": [Color(0.80, 0.82, 0.86), Color(0.47, 0.50, 0.56), Color(0.97, 0.98, 1.0)],
	"gold": [Color(0.95, 0.76, 0.28), Color(0.62, 0.42, 0.08), Color(1.0, 0.93, 0.62)],
}
const RIBBON := {"bronze": Color(0.42, 0.13, 0.12), "silver": Color(0.13, 0.22, 0.45), "gold": Color(0.62, 0.12, 0.10)}

var medal := "": ## "" | bronze | silver | gold
	set(v):
		medal = v
		queue_redraw()
var dim := false: ## a medal not yet won, shown as what it would be
	set(v):
		dim = v
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(34, 40)


func _draw() -> void:
	var r: float = minf(size.x * 0.5, size.y * 0.42) - 1.0
	paint(self, Vector2(size.x * 0.5, size.y - r - 1.0), r, medal, 0.38 if dim else 1.0)


static func paint(ci: CanvasItem, c: Vector2, r: float, kind: String, alpha: float = 1.0, ribbon: bool = true) -> void:
	## the disc centred on c, its ribbon rising above it
	if not METAL.has(kind):
		## no medal: the ring where one will hang
		ci.draw_arc(c, r * 0.86, 0.0, TAU, 40, Color(0.5, 0.42, 0.3, 0.55 * alpha), maxf(1.5, r * 0.1), true)
		return
	var face: Color = METAL[kind][0]
	var rim: Color = METAL[kind][1]
	var shine: Color = METAL[kind][2]
	if ribbon:
		## two tails of ribbon behind the disc, a lighter stripe down each
		var rb: Color = RIBBON[kind]
		for side in [-1.0, 1.0]:
			var top: Vector2 = c + Vector2(side * r * 0.62, -r * 1.75)
			var pts := PackedVector2Array([top + Vector2(-r * 0.36, 0), top + Vector2(r * 0.36, 0), c + Vector2(side * r * 0.1 + r * 0.36, -r * 0.2), c + Vector2(side * r * 0.1 - r * 0.36, -r * 0.2)])
			ci.draw_colored_polygon(pts, Color(rb, alpha))
			ci.draw_line(top, c + Vector2(side * r * 0.1, -r * 0.2), Color(rb.lightened(0.45), alpha * 0.9), maxf(1.0, r * 0.12), true)
	ci.draw_circle(c + Vector2(0, r * 0.08), r, Color(0, 0, 0, 0.35 * alpha))
	ci.draw_circle(c, r, Color(rim, alpha))
	ci.draw_circle(c, r * 0.84, Color(face, alpha))
	ci.draw_arc(c, r * 0.84, PI * 1.05, PI * 1.75, 16, Color(shine, alpha * 0.9), maxf(1.0, r * 0.1), true)
	ci.draw_arc(c, r * 0.62, 0.0, TAU, 32, Color(rim, alpha * 0.7), maxf(1.0, r * 0.06), true)
	## a five-pointed star struck in the middle
	var star: PackedVector2Array = Style.shape_points("star", c, r * 0.46)
	ci.draw_colored_polygon(star, Color(rim.darkened(0.1), alpha))
	ci.draw_colored_polygon(Style.shape_points("star", c - Vector2(0, r * 0.04), r * 0.4), Color(shine, alpha * 0.85))
