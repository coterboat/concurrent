## How much of the game's time a probe's frame really gets, free and under steady() (v2.9.4: the pace on a slow box).
##   $G --headless --path . res://tools/probe.tscn -- --script=res://tools/study/probe_pace.gd --slow=500
## (--slow=MS draws every frame MS slower, as a software-GL box does; --box=K plays each frame as K/60 s.) On a box
## drawing two frames a second, steady(0.25) must read 0.250 a frame and steady(1/60) 0.017: before v2.9.4 they
## read 0.067 and 0.004, and v22 never left its first battle.
extends RefCounted
func run(p) -> void:
	for mode in ["free", "coarse", "fine"]:
		if mode == "coarse":
			p.steady(true, 0.25)
		elif mode == "fine":
			p.steady(true, 1.0 / 60.0)
		await p.frames(6)
		var t0: int = Time.get_ticks_msec()
		var g := 0.0
		for i in 10:
			await p.get_tree().process_frame
			g += p.get_process_delta_time()
		p.log("%s: 10 frames, %.2f s real, %.3f s of the game's (%.3f a frame), time_scale %.3f, cap %d" % [mode, (Time.get_ticks_msec() - t0) / 1000.0, g, g / 10.0, Engine.time_scale, Engine.max_physics_steps_per_frame])
