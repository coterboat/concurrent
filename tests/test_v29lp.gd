## v2.11 the living pictures (game/ui/living_picture.gd, assets/living/*/living.json), as facts: every stack is whole;
## the same moment is the same picture; the camera starts at rest; and at no moment, on no shape of screen, with the
## pointer in any corner, does a layer that runs to the painting's edge show that edge.
extends RefCounted

const LP := preload("res://game/ui/living_picture.gd")
const SCREENS := [Vector2(1440, 900), Vector2(1920, 1080), Vector2(1252, 783), Vector2(1366, 768), Vector2(1024, 768), Vector2(2560, 1080)]
const CORNERS := [Vector2.ZERO, Vector2(1, 1), Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1)]


func run(report: Callable, tree: SceneTree = null) -> void:
	report.call(LP.read("no_such_picture").is_empty() and LP.over(null, "x") == null, "living: a picture with no stack has none, and nothing is laid over nothing")
	report.call(LP.name_for("res://assets/art/splash_title.webp") == "splash_title", "living: a stack is found by its painting's own name")
	if not DirAccess.dir_exists_absolute("res://assets/living"):
		return ## (every stack taken out: the paintings and the films show, as before)
	for n in DirAccess.get_directories_at("res://assets/living"):
		_one(report, n, tree)


func _one(report: Callable, n: String, tree: SceneTree) -> void:
	var d: Dictionary = LP.read(n)
	report.call(not d.is_empty() and ResourceLoader.exists(str(d.get("painting", ""))) and LP.name_for(str(d["painting"])) == n, "living %s: every layer is in the build, and the flat painting it stands for" % n)
	if d.is_empty() or tree == null:
		return
	var p: Control = LP.new()
	p.setup(n)
	tree.root.add_child(p)
	if (p.get("_nodes") as Array).is_empty():
		p.call("_build") ## (the runner's tree isn't up yet, so no _ready)
	p.mode = "full"
	var c0: Dictionary = p.camera(0.0)
	report.call((c0["lean"] as Vector2).length() < 0.01 and absf(float(c0["zoom"]) - 1.0) < 0.001, "living %s: it starts from the painting at rest" % n)
	report.call(str(p.camera(7.3)) == str(p.camera(7.3)) and str(p.lamps_at(3.1)) == str(p.lamps_at(3.1)), "living %s: the same moment is the same picture" % n)
	if str(d.get("ink", "")) == "true" or bool(d.get("cut", false)):
		p.queue_free()
		return ## (an engraving and a cut-out have no edge to run out of)
	var w := Vector2(float(d["w"]), float(d["h"]))
	var worst := 1e9
	var where := ""
	var looked := 0
	for opens in [true, false]:
		p.opening = opens
		for s in SCREENS:
			p.set_anchors_preset(Control.PRESET_TOP_LEFT)
			p.size = s
			for corner in CORNERS:
				for i in 60:
					p.seek(float(i) * (0.25 if opens else 3.7), corner)
					for node in p.get("_nodes"):
						if not (node["layer"] as Dictionary).has("file"):
							continue
						var sp: Sprite2D = node["node"]
						var at: Vector2 = node["at"]
						var end: Vector2 = at + sp.texture.get_size()
						var xf: Transform2D = (p.get("_stage") as Node2D).transform * sp.transform
						var a: Vector2 = xf * Vector2.ZERO
						var b: Vector2 = xf * sp.texture.get_size()
						for gap in [[at.x <= 0.0, -a.x, "left"], [at.y <= 0.0, -a.y, "top"], [end.x >= w.x, b.x - s.x, "right"], [end.y >= w.y, b.y - s.y, "foot"]]:
							looked += 1 if bool(gap[0]) else 0
							if bool(gap[0]) and float(gap[1]) < worst:
								worst = float(gap[1])
								where = "%s's %s at %.1f s on %s%s" % [str(node["layer"]["id"]), gap[2], p.t, s, ", opening" if opens else ""]
	report.call(looked > 10000 and worst >= 0.0, "living %s: no layer's edge comes into view (the nearest: %s, %.1f px to spare)" % [n, where, worst])
	p.queue_free()
