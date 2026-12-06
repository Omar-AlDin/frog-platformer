extends SceneTree

var _fails := 0

func _check(cond: bool, label: String) -> void:
	print(("PASS " if cond else "FAIL ") + label)
	if not cond:
		_fails += 1

func _player() -> Node:
	return current_scene.get_node("Player")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	change_scene_to_file("res://scenes/stages/stage_1.tscn")
	await create_timer(0.5).timeout
	_check(current_scene.get_script().get_global_name() == &"Stage", "main stage root uses Stage script")
	_check(_player().fall_limit == 400.0, "player read fall_limit from stage")
	_check(_player().is_on_floor(), "player landed")

	# Fall death
	var first_id := current_scene.get_instance_id()
	_player().global_position.y = 500.0
	await physics_frame
	await physics_frame
	_check(_player().is_dead, "falling past fall_limit kills the player")
	_check(_player().get_node("AnimatedSprite2D").animation == &"hit", "hit animation plays")
	await create_timer(0.3).timeout
	_check(current_scene.get_instance_id() == first_id, "scene not reloaded before delay")
	await create_timer(0.6).timeout
	_check(current_scene.get_instance_id() != first_id, "scene reloaded after delay")

	# Spike death
	await create_timer(0.3).timeout
	var spike: Node2D = current_scene.get_node("Spike")
	_player().global_position = spike.global_position + Vector2(0, -6)
	await create_timer(0.2).timeout
	_check(_player().is_dead, "spike kills the player")

	print("FAILS: ", _fails)
	quit(_fails)
