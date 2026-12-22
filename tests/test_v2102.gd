## v2.10.2: Playtest Notes, what a kernel test can see: when it is on, and that it reads the build. The key, the
## picture and the pause are probe v210n's.
extends RefCounted

const Notes := preload("res://game/core/playtest_notes.gd")


func run(report: Callable, _tree: SceneTree = null) -> void:
	var none := PackedStringArray()
	var asked := PackedStringArray(["--notes"])
	report.call(Notes.wanted(none, none, true, false, true), "v2.10.2: a player's sitting from the project keeps notes")
	report.call(not Notes.wanted(none, none, false, false, true) and Notes.wanted(none, asked, false, false, true),
		"v2.10.2: an exported build keeps none unless it is started with --notes")
	report.call(not Notes.wanted(PackedStringArray(["--script", "res://tools/first_war.gd"]), asked, true, false, true)
		and not Notes.wanted(PackedStringArray(["-s", "x.gd"]), asked, true, false, true)
		and not Notes.wanted(none, asked, true, true, true) and not Notes.wanted(none, asked, true, false, false),
		"v2.10.2: a script's run, a headless run and a run on another save slot keep none, asked or not")
	## a checkout, a worktree and packed refs, made here: the real ones differ by machine
	var root := "user://test_notes_git"
	var files := {
		"a/HEAD": "ref: refs/heads/x\n", "a/refs/heads/x": "1111111122222222\n",
		"a/packed-refs": "# pack-refs\n3333333344444444 refs/heads/y\n",
		"a/worktrees/w/HEAD": "ref: refs/heads/y\n", "a/worktrees/w/commondir": "../..\n",
		"b/.git": "gitdir: ../a/worktrees/w\n", "c/HEAD": "5555555566666666\n",
	}
	for f in files:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(root.path_join(str(f)).get_base_dir()))
		var out := FileAccess.open(root.path_join(str(f)), FileAccess.WRITE)
		out.store_string(str(files[f]))
		out.close()
	var at: String = ProjectSettings.globalize_path(root)
	var got := [Notes.commit(at.path_join("a")), Notes.commit(at.path_join("b/.git")), Notes.commit(at.path_join("c")), Notes.commit(at.path_join("nowhere"))]
	report.call(got == ["11111111", "33333333", "55555555", ""], "v2.10.2: the commit is read from a clone, a worktree, a detached head, and no git at all: %s" % [got])
	_clear(at)


func _clear(dir: String) -> void:
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(f))
	var d := DirAccess.open(dir)
	if d != null:
		d.include_hidden = true
		for f in d.get_files():
			d.remove(f)
	for s in DirAccess.get_directories_at(dir):
		_clear(dir.path_join(s))
	DirAccess.remove_absolute(dir)
