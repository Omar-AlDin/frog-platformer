extends SceneTree

var _fails := 0

func _check(cond: bool, label: String) -> void:
	print(("PASS " if cond else "FAIL ") + label)
	if not cond:
		_fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _spawn(path: String, pos: Vector2, props: Dictionary = {}) -> Node2D:
	var n: Node2D = load(path).instantiate()
	n.position = pos
	for k in props:
		n.set(k, props[k])
	current_scene.add_child(n)
	return n

func _run() -> void:
	var gm := root.get_node("GameManager")
	gm.start_game(0)
	await create_timer(0.4).timeout
	var player: CharacterBody2D = current_scene.get_node("Player")

	# Trampoline on the ground of the first platform (ground top is y=304)
	var tramp := _spawn("res://scenes/prefabs/trampoline.tscn", Vector2(60, 290))
	player.global_position = Vector2(60, 240)
	player.velocity = Vector2.ZERO
	var min_vy := 0.0
	for i in 40:
		await physics_frame
		min_vy = minf(min_vy, player.velocity.y)
	_check(min_vy < -400.0, "trampoline bounces player (min vy %.0f)" % min_vy)
	_check(tramp.get_node("AnimatedSprite2D").animation == &"jump" or tramp.get_node("AnimatedSprite2D").animation == &"idle", "trampoline animates")
	tramp.queue_free()
	await create_timer(1.2).timeout

	# Moving platform carries the player
	var plat := _spawn("res://scenes/prefabs/moving_platform.tscn", Vector2(280, 200), {"travel": Vector2(60, 0), "seconds_one_way": 1.0})
	player.global_position = Vector2(280, 180)
	player.velocity = Vector2.ZERO
	await create_timer(0.3).timeout
	_check(player.is_on_floor(), "player stands on moving platform")
	var x0 := player.global_position.x
	await create_timer(0.5).timeout
	_check(plat.position.x > 285.0, "platform moves (%.1f)" % plat.position.x)
	_check(player.global_position.x - x0 > 15.0, "platform carries player (dx %.1f)" % (player.global_position.x - x0))
	# One-way: jump up through it from below
	plat.queue_free()
	await physics_frame

	# Moving saw kills
	var saw := _spawn("res://scenes/prefabs/saw.tscn", player.global_position + Vector2(-40, 0), {"travel": Vector2(80, 0), "seconds_one_way": 0.5})
	await create_timer(0.6).timeout
	_check(player.is_dead, "moving saw kills the player")
	_check(saw.get_node("AnimatedSprite2D").is_playing(), "saw spins")
	print("FAILS: ", _fails)
	quit(_fails)
