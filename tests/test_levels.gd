extends SceneTree
## Plays the hard moves of stage 2 and 3 with simulated input to prove they
## can be done: trampoline jumps over pillars and moving-platform crossings.

const TILE := 16

var _fails := 0
var _player  # untyped: Player is a class_name, which --script files cannot reference

func _check(cond: bool, label: String) -> void:
	print(("PASS " if cond else "FAIL ") + label)
	if not cond:
		_fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _tile_x(x: int) -> float:
	return x * TILE + 8

func _alive() -> bool:
	return is_instance_valid(_player) and not _player.is_dead

func _px() -> float:
	return _player.global_position.x if is_instance_valid(_player) else -1.0

func _load(index: int) -> void:
	root.get_node("GameManager").start_game(index)
	await create_timer(0.3).timeout
	_player = current_scene.get_node("Player")
	# This test checks the jumps only; enemies are covered by test_enemy.
	for n in current_scene.get_children():
		if String(n.name).begins_with("Enemy"):
			n.free()

## Puts the player standing at tile column x on ground whose top is row `top`.
func _place(x: int, top: int) -> void:
	_player.global_position = Vector2(_tile_x(x), top * TILE - 12)
	_player.velocity = Vector2.ZERO
	await create_timer(0.25).timeout

func _tap(action: StringName) -> void:
	Input.action_press(action)
	await physics_frame
	await physics_frame
	Input.action_release(action)

func _release_all() -> void:
	for a in [&"move_left", &"move_right", &"jump", &"dash"]:
		Input.action_release(a)

func _wait_until(cond: Callable, timeout: float) -> bool:
	var t := 0.0
	while t < timeout:
		if not _alive() or cond.call():
			return _alive()
		await physics_frame
		t += 1.0 / 60.0
	return false

## Jumps right, holding right until the player is past target.call() (an x
## position, re-read every frame so it can follow a moving platform), then lands.
func _jump_right_to(target: Callable) -> void:
	Input.action_press(&"move_right")
	await _tap(&"jump")
	await _wait_until(func() -> bool: return _px() >= target.call(), 1.2)
	Input.action_release(&"move_right")
	await _wait_until(func() -> bool: return _player.is_on_floor(), 2.0)
	_release_all()

func _on(platform: Node2D) -> bool:
	return _alive() and _player.is_on_floor() and absf(_px() - platform.global_position.x) < 22.0

## Walks right onto a trampoline, double-jumps near the top of the bounce and
## keeps holding right until landing.
func _trampoline_run(start_x: int, start_top: int) -> void:
	await _place(start_x, start_top)
	Input.action_press(&"move_right")
	await _wait_until(func() -> bool: return _player.velocity.y < -400.0, 3.0)
	await _wait_until(func() -> bool: return _player.velocity.y > -40.0, 2.0)
	await _tap(&"jump")
	await _wait_until(func() -> bool: return _player.is_on_floor() and _player.velocity.y >= 0.0, 3.0)
	_release_all()
	await create_timer(0.1).timeout

func _run() -> void:
	# Stage 2 ------------------------------------------------------------
	await _load(1)
	_check(current_scene.get("camera_limits").size.x == 80 * TILE, "stage 2 camera limits cover 80 tiles")
	await _trampoline_run(27, 17)
	_check(_alive() and _px() >= 36 * TILE, "stage 2: trampoline gets over the pillar (x %.0f)" % _px())

	await _load(1)
	var plat: Node2D = current_scene.get_node("MovingPlatform")
	await _place(46, 19)
	await _wait_until(func() -> bool: return absf(plat.global_position.x - _tile_x(49)) < 6.0, 6.0)
	await _jump_right_to(func() -> float: return plat.global_position.x - 4.0)
	_check(_on(plat), "stage 2: boarded the moving platform")
	await _wait_until(func() -> bool: return plat.global_position.x > _tile_x(49) + 106.0, 6.0)
	await _jump_right_to(func() -> float: return 59 * TILE + 24.0)
	_check(_alive() and _px() > 59 * TILE, "stage 2: crossed the pit (x %.0f)" % _px())

	# Stage 3 ------------------------------------------------------------
	await _load(2)
	_check(current_scene.get("camera_limits").size.x == 120 * TILE, "stage 3 camera limits cover 120 tiles")
	await _trampoline_run(61, 19)
	_check(_alive() and _player.global_position.y < 12 * TILE, "stage 3: trampoline reaches the high pillar (y %.0f)" % _player.global_position.y)

	await _load(2)
	var p1: Node2D = current_scene.get_node("MovingPlatform")
	var p2: Node2D = current_scene.get_node("MovingPlatform2")
	await _place(21, 19)
	await _wait_until(func() -> bool: return absf(p1.global_position.x - _tile_x(24)) < 6.0, 6.0)
	await _jump_right_to(func() -> float: return p1.global_position.x - 4.0)
	_check(_on(p1), "stage 3: boarded platform 1")
	# Leave when platform 1 is at its right end and platform 2 is in its left half.
	await _wait_until(func() -> bool: return p1.global_position.x > _tile_x(24) + 88.0 and p2.global_position.x < _tile_x(34) + 40.0, 15.0)
	await _jump_right_to(func() -> float: return p2.global_position.x - 4.0)
	_check(_on(p2), "stage 3: jumped from platform 1 to platform 2")
	await _wait_until(func() -> bool: return p2.global_position.x > _tile_x(34) + 74.0, 6.0)
	await _jump_right_to(func() -> float: return 41 * TILE + 24.0)
	_check(_alive() and _px() > 41 * TILE, "stage 3: reached checkpoint ground (x %.0f)" % _px())

	# Final pit: vertical platform, then horizontal platform, then the finish.
	await _load(2)
	var p3: Node2D = current_scene.get_node("MovingPlatform3")
	var p4: Node2D = current_scene.get_node("MovingPlatform4")
	await _place(92, 19)
	await _wait_until(func() -> bool: return p3.global_position.y > 17 * TILE + 2.0, 6.0)
	await _jump_right_to(func() -> float: return p3.global_position.x - 4.0)
	_check(_on(p3), "stage 3: boarded the vertical platform")
	await _wait_until(func() -> bool: return p3.global_position.y < 15 * TILE and p4.global_position.x < _tile_x(99) + 12.0, 10.0)
	await _jump_right_to(func() -> float: return p4.global_position.x - 4.0)
	_check(_on(p4), "stage 3: jumped to the last platform")
	await _wait_until(func() -> bool: return p4.global_position.x > _tile_x(99) + 42.0, 6.0)
	await _jump_right_to(func() -> float: return 105 * TILE + 24.0)
	_check(_alive() and _px() > 105 * TILE, "stage 3: reached the finish ground (x %.0f)" % _px())

	# Vertical saw in the corridor comes down to player height.
	var vsaw: Node2D = current_scene.get_node("Saw3")
	var lowest := vsaw.global_position.y
	for i in 90:
		await physics_frame
		lowest = maxf(lowest, vsaw.global_position.y)
	_check(lowest + 15.0 > 19 * TILE - 24, "stage 3: vertical saw comes down to player height (bottom %.0f)" % (lowest + 15.0))

	_release_all()
	print("FAILS: ", _fails)
	quit(_fails)
