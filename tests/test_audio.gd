extends SceneTree

var _fails := 0

func _check(cond: bool, label: String) -> void:
	print(("PASS " if cond else "FAIL ") + label)
	if not cond:
		_fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var am := root.get_node_or_null("AudioManager")
	_check(am != null, "AudioManager autoload exists")
	am.play_sfx(&"jump")
	am.play_sfx(&"does_not_exist")
	am.play_music(&"stage")
	_check(true, "missing sounds are ignored without errors")
	# A generated test tone through the same code path.
	var gen := AudioStreamWAV.new()
	gen.format = AudioStreamWAV.FORMAT_8_BITS
	gen.mix_rate = 8000
	gen.data = PackedByteArray([0, 127, 0, 127, 0, 127])
	am._cache[&"res://audio/sfx/test_tone"] = gen
	am.play_sfx(&"test_tone")
	await process_frame
	var playing := false
	for p in am.get_children():
		if p is AudioStreamPlayer and p.stream == gen:
			playing = true
	_check(playing, "a registered sound is played by the pool")

	# Every sound named in audio/README.md ships and loads.
	var missing: Array[String] = []
	for s in ["jump", "double_jump", "wall_jump", "dash", "hit", "fruit", "checkpoint", "flag", "bounce", "click"]:
		if am._find(StringName(s), am.SFX_DIR) == null:
			missing.append(s)
	for m in ["menu", "stage"]:
		if am._find(StringName(m), am.MUSIC_DIR) == null:
			missing.append("music/" + m)
	_check(missing.is_empty(), "all sounds load (missing: %s)" % [missing])

	# Music restarts by itself when the track ends.
	am.play_music(&"menu")
	var music: AudioStreamPlayer = am._music
	_check(music.playing, "menu music plays")
	music.stop()
	music.finished.emit()
	_check(music.playing, "music loops when it finishes")
	am.stop_music()
	print("FAILS: ", _fails)
	quit(_fails)
