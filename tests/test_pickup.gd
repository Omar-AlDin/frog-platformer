extends SceneTree

var _fails := 0

func _check(cond: bool, label: String) -> void:
	print(("PASS " if cond else "FAIL ") + label)
	if not cond:
		_fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	change_scene_to_file("res://scenes/stages/stage_1.tscn")
	await create_timer(0.4).timeout
	var player: Node2D = current_scene.get_node("Player")
	_check(player.is_in_group("player"), "player is in the player group")
	_check(get_nodes_in_group("player").size() == 1, "exactly one node in player group")
	var fruit: Node2D = current_scene.get_node("Fruit")
	var sprite: AnimatedSprite2D = fruit.get_node("AnimatedSprite2D")
	player.global_position = fruit.global_position
	await create_timer(0.1).timeout
	_check(is_instance_valid(fruit) and sprite.animation == &"collected", "collected animation plays on pickup")
	_check(root.get_node("GameManager").get_fruit_count() == 1, "fruit counted once")
	await create_timer(0.6).timeout
	_check(not is_instance_valid(fruit), "fruit freed after collected animation")
	print("FAILS: ", _fails)
	quit(_fails)
