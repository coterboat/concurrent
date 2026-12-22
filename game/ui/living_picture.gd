## v2.11 A LIVING PICTURE: a painting cut into depth layers, moved like a multiplane camera. One node for every
## picture; what moves and how is data beside the art (assets/living/<name>/living.json, docs/ASSETS.md "Living
## pictures"). It gives: a slow drift of the camera, an authored opening move, the near things following the pointer a
## little, cloth, water and smoke that stir where the json says so, ships that ride and breasts that breathe (a layer's
## own sway about a pivot, with a parent), lamps that flicker (over a normal map when there is one), sunbeams and dust.
##
## It is silent, draws no random number (every motion is a function of `t`, so a clip is the same twice), takes no click,
## and shows the flat painting when a stack is missing or Settings say Still. The game's rules never see it.
##   Settings "living": full | gentle (half the drift, no opening move, no pointer) | films (the loops of v1.9, and stills
##   where there were none) | still.   "motion" off (Films: Still paintings) stills it too.
## No autoload is named here, so a test can preload it.
extends Control

const ROOT := "res://assets/living/%s/living.json"
const MAX := 4 ## stirred regions, and lamps, to a layer

static var _shader: Shader
static var _beam: Shader
static var _dot: Texture2D
static var _specs := {}

var spec: Dictionary = {}
var name_of := ""
var t := 0.0 ## the picture's own clock, in seconds
var mode := "full"
var opening := false ## play the authored opening move first
var fit := "cover" ## cover (the whole of a screen) | contain (a plate in its column)
var pointer := Vector2.ZERO ## where the eye leans, -1..1 (smoothed)
var pointer_goal := Vector2.ZERO
var held := false ## a probe's or the study's: the clock and the pointer stand where they were put
var _stage: Node2D
var _nodes: Array = [] ## [{node, layer, mat, size}] back to front


# ---------------------------------------------------------------- what there is

static func wanted() -> String:
	## full | gentle | films | still, as the player has it
	var loop := Engine.get_main_loop() as SceneTree
	var st: Node = loop.root.get_node_or_null("Settings") if loop != null else null
	if st == null:
		return "full"
	if str(st.get_value("motion", "all")) == "off":
		return "still"
	var m: String = str(st.get_value("living", "full"))
	return m if m in ["full", "gentle", "films", "still"] else "full"


static func name_for(picture: String) -> String:
	## the stack's folder for a painting: its file's own name
	return picture.get_file().get_basename()


static func read(name: String) -> Dictionary:
	## the picture's json, or {} when there is no stack or any of its layers isn't in the build
	if _specs.has(name):
		return _specs[name]
	var out := {}
	var path: String = ROOT % name
	if name != "" and FileAccess.file_exists(path):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if typeof(d) == TYPE_DICTIONARY and not (d.get("layers", []) as Array).is_empty():
			out = d
			for l in d["layers"]:
				if l.has("file") and not ResourceLoader.exists(path.get_base_dir().path_join(str(l["file"]))):
					out = {}
					break
	_specs[name] = out
	return out


static func available(name: String) -> bool:
	return wanted() in ["full", "gentle"] and not read(name).is_empty()


static func over(rect: TextureRect, picture: String) -> Control:
	## lay the living picture over a TextureRect that shows its painting, in the same crop and dimming. Null (and the
	## rect as it was) without one. The rect keeps its painting: it is what shows while Settings say Still
	var n: String = name_for(picture)
	if rect == null:
		return null
	var was: Node = rect.get_node_or_null("Living")
	if was != null: ## (a page turned: the last page's goes, and the rect shows its painting again)
		rect.remove_child(was)
		was.queue_free()
		rect.self_modulate.a = 1.0
	if read(n).is_empty():
		return null
	var lp: Control = load("res://game/ui/living_picture.gd").new()
	lp.name = "Living"
	lp.fit = "contain" if rect.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED else "cover"
	lp.setup(n)
	rect.add_child(lp)
	return lp


# ---------------------------------------------------------------- the node

func setup(name: String) -> bool:
	name_of = name
	spec = read(name)
	return not spec.is_empty()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if fit == "contain" else CanvasItem.TEXTURE_FILTER_PARENT_NODE
	_build()
	resized.connect(_pose)
	if fit == "contain" and get_parent() is Control:
		## a plate in its column: the picture's own frame, so nothing that moves leaves it
		(get_parent() as Control).resized.connect(_frame)
		_frame()
	var st: Node = get_node_or_null("/root/Settings")
	if st != null and st.has_signal("changed"):
		st.connect("changed", _settle)
	_settle()


func _frame() -> void:
	if not get_parent() is Control:
		return ## (taken off its page, and on its way out)
	var room: Vector2 = (get_parent() as Control).size
	var w := Vector2(float(spec.get("w", 1)), float(spec.get("h", 1)))
	var k: float = minf(room.x / w.x, room.y / w.y)
	set_anchors_preset(PRESET_TOP_LEFT)
	position = (room - w * k) * 0.5
	size = w * k


func _settle() -> void:
	mode = wanted()
	visible = mode in ["full", "gentle"] and not _nodes.is_empty()
	set_process(visible)
	var under: TextureRect = get_parent() as TextureRect
	if under != null:
		## the flat painting under it is drawn only when it is what shows (ink and cut-outs would print twice)
		under.self_modulate.a = 0.0 if visible else 1.0
	_pose()


func _load(file: String) -> Texture2D:
	return load((ROOT % name_of).get_base_dir().path_join(file)) as Texture2D


func _build() -> void:
	if spec.is_empty():
		return
	if _shader == null:
		_shader = Shader.new()
		_shader.code = LAYER
		_beam = Shader.new()
		_beam.code = BEAM
		var g := Gradient.new()
		g.set_color(0, Color.WHITE)
		g.set_color(1, Color(1, 1, 1, 0))
		var gt := GradientTexture2D.new()
		gt.gradient = g
		gt.fill = GradientTexture2D.FILL_RADIAL
		gt.fill_from = Vector2(0.5, 0.5)
		gt.fill_to = Vector2(1.0, 0.5)
		gt.width = 16
		gt.height = 16
		_dot = gt
	_stage = Node2D.new()
	if bool(spec.get("ink", false)):
		## an engraving: its layers are ink on white paper, stacked by themselves, then printed onto the page (multiplied)
		var press := CanvasGroup.new()
		var ink := ShaderMaterial.new()
		ink.shader = Shader.new()
		ink.shader.code = INK
		press.material = ink
		add_child(press)
		var white := Polygon2D.new()
		var w := Vector2(float(spec["w"]), float(spec["h"]))
		white.polygon = PackedVector2Array([-w, Vector2(w.x, -w.y), w, Vector2(-w.x, w.y)])
		_stage.add_child(white)
		press.add_child(_stage)
	else:
		add_child(_stage)
	for l in spec["layers"]:
		if l.has("file"):
			_nodes.append(_picture(l))
		elif l.has("beams"):
			_nodes.append(_beams(l))
		elif l.has("motes"):
			var m := _Motes.new()
			m.spec = l["motes"]
			m.dot = _dot
			_stage.add_child(m)
			_nodes.append({"node": m, "layer": l, "mat": null, "at": Vector2.ZERO})


func _picture(l: Dictionary) -> Dictionary:
	var s := Sprite2D.new()
	s.centered = false
	s.texture = _load(str(l["file"]))
	var at := _v2(l.get("at", [0, 0]))
	var out := {"node": s, "layer": l, "mat": null, "at": at}
	var stirs: Array = l.get("stir", [])
	var lamps: Array = spec.get("lamps", []) if bool(l.get("lit", true)) else []
	if not stirs.is_empty() or not lamps.is_empty():
		var m := ShaderMaterial.new()
		m.shader = _shader
		m.set_shader_parameter("at", at)
		m.set_shader_parameter("px", s.texture.get_size() if s.texture != null else Vector2.ONE)
		var kind := PackedVector4Array()
		var rect := PackedVector4Array()
		var root := PackedVector4Array()
		var more := PackedVector4Array()
		for i in MAX:
			var f: Dictionary = stirs[i] if i < stirs.size() else {}
			var r: Array = f.get("rect", [-9999, -9999, 99999, 99999])
			var a: Vector2 = _v2(f.get("from", [0, 0]))
			var d: Vector2 = _v2(f.get("dir", [1, 0])).normalized()
			kind.append(Vector4(float({"cloth": 1, "water": 2, "flow": 3, "waver": 4, "breathe": 5}.get(str(f.get("kind", "")), 0)), float(f.get("amp", 4.0)), TAU / maxf(float(f.get("secs", 4.0)), 0.1), float(f.get("feather", 30.0))))
			rect.append(Vector4(float(r[0]), float(r[1]), float(r[0]) + float(r[2]), float(r[1]) + float(r[3])))
			root.append(Vector4(a.x, a.y, d.x, d.y))
			more.append(Vector4(float(f.get("long", 100.0)), float(f.get("waves", 1.0)), float(f.get("shade", 0.0)), float(f.get("phase", 0.0))))
		m.set_shader_parameter("stirs", mini(stirs.size(), MAX))
		m.set_shader_parameter("kind", kind)
		m.set_shader_parameter("rect", rect)
		m.set_shader_parameter("root", root)
		m.set_shader_parameter("more", more)
		m.set_shader_parameter("lamps", mini(lamps.size(), MAX))
		if l.has("normal"):
			m.set_shader_parameter("normal_tex", _load(str(l["normal"])))
			m.set_shader_parameter("shaped", 1.0)
		s.material = m
		out["mat"] = m
	_stage.add_child(s)
	return out


func _beams(l: Dictionary) -> Dictionary:
	## sun through a window: a slanted sheet of soft bands, added over what is behind it
	var b: Dictionary = l["beams"]
	var a := _v2(b["from"])
	var e := _v2(b["to"])
	var d := _v2(b["fall"])
	var pg := Polygon2D.new()
	pg.polygon = PackedVector2Array([a, e, e + d, a + d])
	pg.uv = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	pg.texture = _dot ## (a polygon hands its uv on only with a texture: read in texels, so scaled below)
	pg.uv = PackedVector2Array([Vector2(0, 0), Vector2(16, 0), Vector2(16, 16), Vector2(0, 16)])
	var m := ShaderMaterial.new()
	m.shader = _beam
	var c: Array = b.get("color", [1.0, 0.85, 0.6])
	m.set_shader_parameter("tone", Vector3(float(c[0]), float(c[1]), float(c[2])))
	m.set_shader_parameter("power", float(b.get("power", 0.2)))
	m.set_shader_parameter("bands", float(b.get("bands", 3.0)))
	m.set_shader_parameter("secs", float(b.get("secs", 11.0)))
	pg.material = m
	_stage.add_child(pg)
	return {"node": pg, "layer": l, "mat": m, "at": Vector2.ZERO}


static func _v2(a: Array) -> Vector2:
	return Vector2(float(a[0]), float(a[1]))


func _process(delta: float) -> void:
	if held or not is_visible_in_tree():
		return
	t += minf(delta, 0.1) ## (a slow frame doesn't throw the picture across the screen)
	if mode == "full" and size.x > 0.0 and get_window() != null and get_window().has_focus():
		var m: Vector2 = get_local_mouse_position() / size * 2.0 - Vector2.ONE
		pointer_goal = m.clamp(-Vector2.ONE, Vector2.ONE)
	elif mode != "full":
		pointer_goal = Vector2.ZERO
	pointer = pointer.lerp(pointer_goal, 1.0 - exp(-delta * 2.2))
	_pose()


func seek(at_t: float, at_pointer := Vector2.ZERO) -> void:
	## the picture as it stands at a moment (probes, the study's stills): and it holds there
	held = true
	t = at_t
	pointer = at_pointer
	pointer_goal = at_pointer
	_pose()


func camera(at_t: float) -> Dictionary:
	## where the camera is: {pan (the middle of the view, in the painting's pixels from its own middle), zoom, lean}
	var c: Dictionary = spec.get("camera", {})
	var soft: float = 0.5 if mode == "gentle" else 1.0
	var dr: Dictionary = c.get("drift", {})
	var secs: float = maxf(float(dr.get("secs", 26.0)), 1.0)
	var w: float = TAU * at_t / secs
	## starts from rest: sines only, two of them out of step, so it never quite repeats and never jumps
	var lean := Vector2(float(dr.get("x", 0.0)) * (sin(w) * 0.8 + sin(w * 0.618) * 0.2), float(dr.get("y", 0.0)) * sin(w * 0.77)) * soft
	var zoom: float = 1.0 + float(dr.get("zoom", 0.0)) * (0.5 - 0.5 * cos(w * 0.83)) * soft
	var pan := Vector2.ZERO
	if opening and mode == "full" and c.has("open"):
		var o: Dictionary = c["open"]
		var k: float = 1.0 - ease_out(clampf((at_t - float(o.get("hold", 0.0))) / maxf(float(o.get("secs", 6.0)), 0.1), 0.0, 1.0), str(o.get("ease", "soft")))
		zoom += (float(o.get("zoom", 1.0)) - 1.0) * k
		pan = _v2(o.get("pan", [0, 0])) * k
		lean += _v2(o.get("lean", [0, 0])) * k
	lean += pointer * float(c.get("pointer", 0.0)) * -1.0
	return {"pan": pan, "zoom": zoom, "lean": lean}


static func ease_out(k: float, how: String) -> float:
	match how:
		"line":
			return k
		"out":
			return 1.0 - pow(1.0 - k, 3.0)
	return k * k * k * (k * (k * 6.0 - 15.0) + 10.0) ## soft: from rest to rest


func _pose() -> void:
	if _stage == null or size.x <= 0.0 or size.y <= 0.0:
		return
	var w := Vector2(float(spec.get("w", 1344)), float(spec.get("h", 768)))
	var k: float = (minf(size.x / w.x, size.y / w.y) if fit == "contain" else maxf(size.x / w.x, size.y / w.y)) * float(spec.get("cover", 1.04))
	_stage.position = size * 0.5
	_stage.scale = Vector2(k, k)
	var cam: Dictionary = camera(t)
	var rest: float = float(spec.get("rest_depth", 0.4)) ## the depth that stands still when the camera leans
	var far: float = float(spec.get("far_zoom", 0.6)) ## how much of a push in the farthest layer feels
	var own := {}
	var lights: PackedVector4Array = lamps_at(t)
	for i in _nodes.size():
		var n: Dictionary = _nodes[i]
		var l: Dictionary = n["layer"]
		var d: float = float(l.get("depth", 0.5))
		var z: float = 1.0 + (float(cam["zoom"]) - 1.0) * lerpf(far, 1.0, clampf(d, 0.0, 1.0))
		var xf: Transform2D = _sway(l)
		if l.has("parent") and own.has(str(l["parent"])):
			xf = (own[str(l["parent"])] as Transform2D) * xf
		own[str(l.get("id", i))] = xf
		var view := Transform2D(0.0, Vector2(z, z), 0.0, (-w * 0.5 - (cam["pan"] as Vector2)) * z + (cam["lean"] as Vector2) * (d - rest))
		(n["node"] as Node2D).transform = view * xf * Transform2D(0.0, n["at"] as Vector2)
		if n["mat"] != null:
			(n["mat"] as ShaderMaterial).set_shader_parameter("clock", t)
			if l.has("file"):
				(n["mat"] as ShaderMaterial).set_shader_parameter("lamp", lights)
		elif n["node"] is _Motes:
			(n["node"] as _Motes).t = t
			(n["node"] as _Motes).queue_redraw()


func _sway(l: Dictionary) -> Transform2D:
	## a layer's own movement about its pivot: a hull on the swell, a chest that breathes
	if not l.has("sway"):
		return Transform2D.IDENTITY
	var s: Dictionary = l["sway"]
	var soft: float = 0.6 if mode == "gentle" else 1.0
	var ph: float = TAU * t / maxf(float(s.get("secs", 5.0)), 0.1) + float(s.get("phase", 0.0))
	var pv: Vector2 = _v2(s.get("pivot", [0, 0]))
	var q: float = (sin(ph) + 0.25 * sin(ph * 1.7 + 1.0)) * soft
	var turn: float = deg_to_rad(float(s.get("turn", 0.0))) * q
	var grow := Vector2(1.0 + float(s.get("wide", 0.0)) * q, 1.0 + float(s.get("tall", 0.0)) * q)
	var go := Vector2(float(s.get("x", 0.0)) * sin(ph * 0.5 + 0.7), float(s.get("y", 0.0)) * sin(ph + 1.1)) * soft
	return Transform2D(0.0, pv + go) * Transform2D(turn, grow, 0.0, Vector2.ZERO) * Transform2D(0.0, -pv)


func lamps_at(at_t: float) -> PackedVector4Array:
	## each lamp now: where, how far it reaches, how much brighter or darker than the painting has it
	var out := PackedVector4Array()
	var ls: Array = spec.get("lamps", [])
	var soft: float = 0.5 if mode == "gentle" else 1.0
	for i in MAX:
		if i >= ls.size():
			out.append(Vector4(0, 0, 1, 0))
			continue
		var l: Dictionary = ls[i]
		var p := _v2(l.get("at", [0, 0]))
		var x: float = at_t * float(l.get("quick", 1.0)) + float(i) * 17.3
		var f: float = 0.5 * sin(x * 5.1) + 0.3 * sin(x * 9.7 + 1.3) + 0.2 * sin(x * 2.3 + 0.4)
		if str(l.get("kind", "flame")) == "slow":
			f = sin(x * 0.7) * 0.7 + sin(x * 0.31 + 2.0) * 0.3
		out.append(Vector4(p.x, p.y, maxf(float(l.get("reach", 200.0)), 1.0), float(l.get("power", 0.12)) * f * soft))
	return out


class _Motes extends Node2D:
	## dust in a sunbeam: each speck wanders a path of its own and turns in and out of the light. With a `streak` it is
	## rain, or dirt thrown up: a short line that runs `run` pixels along `go` in about `life` seconds, straight
	var spec: Dictionary = {}
	var dot: Texture2D
	var t := 0.0

	func _draw() -> void:
		if dot == null:
			return
		var r: Array = spec.get("rect", [0, 0, 100, 100])
		var c: Array = spec.get("color", [1.0, 0.9, 0.7])
		var up := LivingPictureMath.pair(spec.get("go", [3, -2]))
		var streak: float = float(spec.get("streak", 0.0))
		var secs: float = maxf(float(spec.get("life", 14.0)), 0.1)
		for i in int(spec.get("count", 30)):
			var a: float = LivingPictureMath.hash1(i * 3 + 1)
			var b: float = LivingPictureMath.hash1(i * 3 + 2)
			var q: float = LivingPictureMath.hash1(i * 3 + 3)
			var life: float = fposmod(a + t / (secs * (1.0 + 0.86 * q)), 1.0)
			if streak > 0.0:
				var way := up.normalized()
				var from := Vector2(float(r[0]) + float(r[2]) * b, float(r[1]) + float(r[3]) * q) + way * float(spec.get("run", 60.0)) * (life - 0.5)
				draw_line(from, from + way * streak * (0.6 + 0.8 * a), Color(float(c[0]), float(c[1]), float(c[2]), sin(life * PI) * float(spec.get("power", 0.6))), float(spec.get("size", 1.2)), true)
				continue
			var at := Vector2(float(r[0]) + float(r[2]) * a, float(r[1]) + float(r[3]) * b) \
				+ up * (life - 0.5) * 20.0 + Vector2(sin(t * 0.5 + a * 30.0), cos(t * 0.37 + b * 30.0)) * 7.0
			var glow: float = sin(life * PI) * (0.35 + 0.65 * pow(0.5 + 0.5 * sin(t * (0.6 + q) + q * 40.0), 2.0))
			var px: float = float(spec.get("size", 3.0)) * (0.5 + q)
			draw_texture_rect(dot, Rect2(at - Vector2(px, px) * 0.5, Vector2(px, px)), false, Color(float(c[0]), float(c[1]), float(c[2]), glow * float(spec.get("power", 0.6))))


class LivingPictureMath:
	static func hash1(i: int) -> float:
		## the same scatter on every machine and every run
		var x: int = (i * 1103515245 + 12345) & 0x7fffffff
		x = ((x >> 7) ^ x) * 48271 & 0x7fffffff
		return float(x % 10007) / 10007.0

	static func pair(a: Array) -> Vector2:
		return Vector2(float(a[0]), float(a[1]))


const LAYER := """shader_type canvas_item;
uniform vec2 at = vec2(0.0);
uniform vec2 px = vec2(1.0);
uniform float clock = 0.0;
uniform int stirs = 0;
uniform vec4 kind[4];
uniform vec4 rect[4];
uniform vec4 root[4];
uniform vec4 more[4];
uniform int lamps = 0;
uniform vec4 lamp[4];
uniform float shaped = 0.0;
uniform sampler2D normal_tex : hint_normal, filter_linear;
varying vec4 tone; // (in fragment() COLOR already has the texture in it: the tint is taken here)

void vertex() {
	tone = COLOR;
}

float inside(vec2 p, vec4 r, float f) {
	vec2 a = smoothstep(r.xy, r.xy + vec2(f), p) * (vec2(1.0) - smoothstep(r.zw - vec2(f), r.zw, p));
	return a.x * a.y;
}

void fragment() {
	vec2 p = at + UV * px;
	vec2 off = vec2(0.0);
	float shine = 1.0;
	vec4 flow = vec4(0.0);
	float flow_t = 0.0;
	for (int i = 0; i < stirs; i++) {
		float w = inside(p, rect[i], kind[i].w);
		if (w <= 0.0) { continue; }
		int k = int(kind[i].x + 0.5);
		float amp = kind[i].y;
		float ph = clock * kind[i].z + more[i].w;
		if (k == 1) {
			// cloth: still at its pole (`from`), freer the further along `dir`
			vec2 d = root[i].zw;
			vec2 q = p - root[i].xy;
			float u = clamp(dot(q, d) / more[i].x, 0.0, 1.0);
			float v = dot(q, vec2(-d.y, d.x)) / more[i].x;
			float a = u * more[i].y * 6.2832 - ph + v * 1.4;
			float free = pow(u, 1.4) * w;
			off += vec2(-d.y, d.x) * amp * free * (sin(a) + 0.35 * sin(a * 1.9 + 1.0));
			off += d * amp * 0.45 * free * sin(a * 0.5 + 0.6);
			shine += more[i].z * free * cos(a);
		} else if (k == 2) {
			// water: level ripples, longer and wider toward the viewer
			float near = clamp((p.y - rect[i].y) / max(rect[i].w - rect[i].y, 1.0), 0.0, 1.0);
			float f = 6.2832 / (more[i].x * (0.35 + near));
			float r1 = sin(p.y * f - ph + sin(p.x * f * 0.21 + ph * 0.4) * 1.6);
			float r2 = sin(p.y * f * 1.7 + ph * 0.8 + p.x * f * 0.33);
			off += vec2(amp * (r1 * 0.7 + r2 * 0.3), amp * 0.25 * r2) * w * (0.3 + 0.7 * near);
			shine += more[i].z * r1 * r2 * w;
		} else if (k == 3) {
			// smoke and cloud: carried along `dir` for ever, two samples a half step apart
			flow += vec4(root[i].zw * amp * w, 0.0, 0.0);
			flow_t = max(flow_t, 0.0) + (flow_t == 0.0 ? ph / 6.2832 : 0.0);
			off += vec2(sin(p.y / more[i].x * 6.2832 + ph * 1.3), cos(p.x / more[i].x * 6.2832 - ph)) * more[i].y * w;
		} else if (k == 4) {
			// a flame or hot air: wavers, more at its tip
			float up = clamp((rect[i].w - p.y) / max(rect[i].w - rect[i].y, 1.0), 0.0, 1.0);
			off.x += amp * w * up * (sin(ph + up * 4.0) + 0.5 * sin(ph * 2.3 + up * 7.0));
		} else if (k == 5) {
			// something asleep: swells from `from` and settles, in quicker than out
			float br = 0.5 + 0.5 * sin(ph + 0.35 * sin(ph));
			off += (p - root[i].xy) / more[i].x * amp * br * w;
		}
	}
	vec4 c;
	if (dot(flow.xy, flow.xy) > 0.0) {
		float a = fract(flow_t);
		float b = fract(flow_t + 0.5);
		vec4 c0 = texture(TEXTURE, UV - (off + flow.xy * (a - 0.5)) / px);
		vec4 c1 = texture(TEXTURE, UV - (off + flow.xy * (b - 0.5)) / px);
		c = mix(c0, c1, abs(2.0 * a - 1.0));
	} else {
		c = texture(TEXTURE, UV - off / px);
	}
	for (int i = 0; i < lamps; i++) {
		vec2 to = lamp[i].xy - p;
		float fall = exp(-dot(to, to) / (lamp[i].z * lamp[i].z));
		float g = lamp[i].w * fall;
		if (shaped > 0.0) {
			vec3 n = texture(normal_tex, UV - off / px).rgb * 2.0 - 1.0;
			vec3 dir = normalize(vec3(to.x, -to.y, lamp[i].z * 0.45));
			g *= 0.25 + 1.5 * max(dot(normalize(n), dir), 0.0);
		}
		shine += g;
	}
	c.rgb *= shine;
	COLOR = c * tone;
}
"""

const INK := """shader_type canvas_item;
render_mode blend_mul, unshaded;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
varying vec4 tone;
void vertex() {
	tone = COLOR;
}
void fragment() {
	vec4 c = textureLod(screen_texture, SCREEN_UV, 0.0);
	vec3 ink = c.a > 0.0 ? c.rgb / c.a : vec3(1.0);
	COLOR = vec4(mix(vec3(1.0), ink * tone.rgb, c.a * tone.a), 1.0);
}
"""

const BEAM := """shader_type canvas_item;
render_mode blend_add;
uniform vec3 tone = vec3(1.0, 0.85, 0.6);
uniform float power = 0.2;
uniform float bands = 3.0;
uniform float secs = 11.0;
uniform float clock = 0.0;
varying vec4 tint;
void vertex() {
	tint = COLOR;
}
void fragment() {
	float u = UV.x;
	float v = UV.y;
	float edge = smoothstep(0.0, 0.18, u) * (1.0 - smoothstep(0.82, 1.0, u));
	float fade = smoothstep(0.0, 0.12, v) * pow(1.0 - v, 1.3);
	float w = 6.2832 * clock / secs;
	float s = 0.62 + 0.25 * sin(u * bands * 6.2832 + w) + 0.13 * sin(u * bands * 14.3 - w * 1.7);
	COLOR = vec4(tone * tint.rgb * tint.a * power * edge * fade * s * (0.85 + 0.15 * sin(w * 0.6)), 1.0);
}
"""
