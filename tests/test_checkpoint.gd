extends SceneTree

var _fails := 0

func _check(cond: bool, label: String) -> void:
	print(("PASS " if cond else "FAIL ") + label)
	if not cond:
		_fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var gm := root.get_node("GameManager")
	gm.start_game(0)
	await create_timer(0.4).timeout
	var stage := current_scene
	var cp: Area2D = load("res://scenes/prefabs/checkpoint.tscn").instantiate()
	cp.position = Vector2(150, 266)
	stage.add_child(cp)
	cp.owner = stage
	await process_frame
	var sprite: AnimatedSprite2D = cp.get_node("AnimatedSprite2D")
	_check(sprite.animation == &"no_flag", "checkpoint starts without flag")
	_check(not gm.has_checkpoint(stage.scene_file_path), "no checkpoint yet")

	stage.get_node("Player").global_position = cp.global_position
	await create_timer(0.1).timeout
	_check(sprite.animation == &"flag_out", "flag_out plays on touch")
	_check(gm.has_checkpoint(stage.scene_file_path), "checkpoint stored for stage_1")
	await create_timer(1.5).timeout
	_check(sprite.animation == &"flag_idle", "flag_idle after flag_out")

	var spawn: Vector2 = cp.respawn_position()
	stage.get_node("Player").die()
	await create_timer(0.75).timeout
	var p: Node2D = current_scene.get_node("Player")
	_check(p.global_position.distance_to(spawn) < 20.0, "respawn at checkpoint (%s vs %s)" % [p.global_position, spawn])
	await create_timer(0.4).timeout
	_check(p.is_on_floor(), "respawned player lands")

	current_scene.get_node("Player").global_position = current_scene.get_node("Flag").global_position
	await create_timer(0.4).timeout
	_check(not gm.has_checkpoint(current_scene.scene_file_path) and gm.checkpoint_level == "", "checkpoint cleared in next stage")
	var p2: Node2D = current_scene.get_node("Player")
	_check(p2.global_position.distance_to(Vector2(100, 200)) < 120.0, "next stage starts at its own spawn (%s)" % p2.global_position)
	print("FAILS: ", _fails)
	quit(_fails)
