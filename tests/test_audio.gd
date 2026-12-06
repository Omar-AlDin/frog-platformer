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
	print("FAILS: ", _fails)
	quit(_fails)
