## The living pictures, for the eye: one picture by itself, as a clip or as stills.
##   a clip:   $G --path . --rendering-driver opengl3 --write-movie out.avi --fixed-fps 24 --resolution 960x600 \
##               res://tools/study/living.tscn -- name=splash_title secs=12 how=living open=1 [mode=gentle] [from=0]
##   stills:   the same without --write-movie, with shots=/dir at=0,3,9 [lean=1,0.5]
##   how=living | film | still (film needs film=res://…ogv; still is the flat painting)
extends Control

const LP := preload("res://game/ui/living_picture.gd")
const Style := preload("res://game/core/style.gd")


func _ready() -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), true)
	Settings.persist = false
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var a := {}
	for x in OS.get_cmdline_user_args():
		if x.contains("="):
			a[x.get_slice("=", 0)] = x.substr(x.find("=") + 1)
	Settings.data["living"] = str(a.get("mode", "full"))
	var name_: String = str(a.get("name", "splash_title"))
	var sp: Dictionary = LP.read(name_)
	var still := TextureRect.new()
	still.texture = Style.tex(str(sp.get("painting", "")))
	still.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	still.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	still.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	if bool(sp.get("ink", false)):
		var page := ColorRect.new()
		page.color = Color(0.93, 0.89, 0.79)
		page.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		add_child(page)
	add_child(still)
	var p: Control = null
	match str(a.get("how", "living")):
		"living":
			p = LP.over(still, str(sp.get("painting", "")))
			p.opening = str(a.get("open", "0")) == "1"
			p.t = float(a.get("from", "0"))
		"film":
			var vp := VideoStreamPlayer.new()
			vp.stream = load(str(a["film"]))
			vp.expand = true
			vp.loop = true
			still.add_child(vp)
			vp.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
			vp.play()
	if a.has("shots"):
		var lean: PackedStringArray = str(a.get("lean", "0,0")).split(",")
		for s in str(a.get("at", "0")).split(","):
			if p != null:
				p.seek(float(s), Vector2(float(lean[0]), float(lean[1])))
			for i in 3:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [a["shots"], name_, s])
		get_tree().quit()
		return
	await get_tree().create_timer(float(a.get("secs", "8"))).timeout
	get_tree().quit()
