extends SceneTree

var _fails := 0

func _check(cond: bool, label: String) -> void:
	print(("PASS " if cond else "FAIL ") + label)
	if not cond:
		_fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	for path in ["res://scenes/stages/stage_1.tscn", "res://scenes/stages/stage_2.tscn", "res://scenes/stages/stage_3.tscn"]:
		change_scene_to_file(path)
		await create_timer(0.4).timeout
		var limits: Rect2i = current_scene.get("camera_limits")
		var cam: Camera2D = current_scene.get_node("Player/Camera2D")
		_check(cam.is_current(), path + " camera is current")
		_check(cam.limit_right == limits.end.x and cam.limit_bottom == limits.end.y, path + " camera limits match stage")
		var center := cam.get_screen_center_position()
		_check(center == Vector2(320, 180), path + " camera starts on the first screen (got %s)" % center)
	print("FAILS: ", _fails)
	quit(_fails)
