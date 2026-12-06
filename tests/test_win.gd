extends SceneTree

var _fails := 0

func _check(cond: bool, label: String) -> void:
	print(("PASS " if cond else "FAIL ") + label)
	if not cond:
		_fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	# Full chain: stage 1 -> 2 -> 3 -> win, by touching each flag.
	change_scene_to_file("res://scenes/stages/stage_1.tscn")
	for expected in ["stage_2.tscn", "stage_3.tscn", "win.tscn"]:
		await create_timer(0.4).timeout
		var flag: Node2D = current_scene.get_node("Flag")
		current_scene.get_node("Player").global_position = flag.global_position
		await create_timer(0.4).timeout
		_check(current_scene.scene_file_path.ends_with(expected), "flag leads to " + expected + " (got " + current_scene.scene_file_path + ")")

	var restart: Button = current_scene.get_node("%RestartButton")
	_check(restart.has_focus(), "restart button has focus")
	restart.pressed.emit()
	await create_timer(0.3).timeout
	_check(current_scene.scene_file_path.ends_with("stage_1.tscn"), "restart goes to stage_1")

	print("FAILS: ", _fails)
	quit(_fails)
