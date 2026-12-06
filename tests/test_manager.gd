extends SceneTree

var _fails := 0

func _check(cond: bool, label: String) -> void:
	print(("PASS " if cond else "FAIL ") + label)
	if not cond:
		_fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _gm() -> Node:
	return root.get_node("GameManager")

func _touch(node_name: String) -> void:
	var target: Node2D = current_scene.get_node(node_name)
	current_scene.get_node("Player").global_position = target.global_position
	await create_timer(0.2).timeout

func _run() -> void:
	_check(root.has_node("GameManager"), "GameManager autoload exists")
	change_scene_to_file("res://scenes/stages/stage_1.tscn")
	await create_timer(0.4).timeout
	var gm := _gm()
	_check(gm.current_level.ends_with("stage_1.tscn"), "current_level is stage_1")
	_check(gm.get_fruit_count() == 0, "starts with 0 fruit")

	await _touch("Fruit")
	_check(gm.get_fruit_count() == 1, "fruit counted once (got %d)" % gm.get_fruit_count())

	current_scene.get_node("Player").die()
	await create_timer(1.0).timeout
	_check(gm.deaths == 1, "death counted")
	_check(gm.get_fruit_count() == 0, "unbanked fruit lost on death")

	await _touch("Fruit")
	await _touch("Fruit2")
	await _touch("Flag")
	await create_timer(0.3).timeout
	_check(gm.current_level.ends_with("stage_2.tscn"), "current_level is stage_2")
	_check(gm.get_fruit_count() == 2 and gm.banked_fruit == 2, "stage_1 fruit banked")
	_check(gm.deaths == 1, "deaths carry across stages")

	gm.reset()
	_check(gm.get_fruit_count() == 0 and gm.deaths == 0, "reset clears state")

	print("FAILS: ", _fails)
	quit(_fails)
