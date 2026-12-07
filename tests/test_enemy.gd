extends SceneTree
## Enemy: patrols and turns at walls and ledges, kills on touch, dies when stomped.

const TILE := 16

var _fails := 0
var _player  # untyped: Player is a class_name, which --script files cannot reference

func _check(cond: bool, label: String) -> void:
	print(("PASS " if cond else "FAIL ") + label)
	if not cond:
		_fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _load_stage_2() -> void:
	root.get_node("GameManager").start_game(1)
	await create_timer(0.3).timeout
	_player = current_scene.get_node("Player")

## Moves the player out of the way: onto the stage 2 checkpoint ground.
func _park_player() -> void:
	_player.global_position = Vector2(46 * TILE + 8, 19 * TILE - 12)
	_player.velocity = Vector2.ZERO

## Watches an enemy for `seconds`; returns [min x, max x, turned?, y moved?].
func _watch(enemy: Node2D, seconds: float) -> Array:
	var lo := enemy.global_position.x
	var hi := lo
	var y := enemy.global_position.y
	var start_dir: int = enemy.get("direction")
	var turned := false
	for i in int(seconds * 60):
		await physics_frame
		lo = minf(lo, enemy.global_position.x)
		hi = maxf(hi, enemy.global_position.x)
		turned = turned or enemy.get("direction") != start_dir
	return [lo, hi, turned, absf(enemy.global_position.y - y) > 0.5]

func _run() -> void:
	await _load_stage_2()
	_park_player()
	var e1: Node2D = current_scene.get_node("Enemy")
	var e2: Node2D = current_scene.get_node("Enemy2")
	_check(e1 != null and e2 != null and e1.has_method("_defeat"), "stage 2 has enemies")

	# Enemy2 starts at x77 walking left on ground 73..78; the step at 68..72 is a wall.
	var w := await _watch(e2, 6.0)
	_check(w[2], "enemy turns around (wall)")
	_check(w[0] >= 72 * TILE and w[1] <= 79 * TILE, "enemy stays between wall and border (%.0f..%.0f)" % [w[0], w[1]])

	# Enemy starts at x11 walking left on ground 1..14 that ends in a pit at 15.
	var l := await _watch(e1, 8.0)
	_check(l[2], "enemy turns around (border wall)")
	_check(l[1] <= 15 * TILE and not l[3], "enemy turns at the ledge instead of falling (max x %.0f)" % l[1])

	# Walking into the enemy kills the player.
	await _load_stage_2()
	e1 = current_scene.get_node("Enemy")
	_player.global_position = e1.global_position + Vector2(-40, 0)
	_player.velocity = Vector2.ZERO
	Input.action_press(&"move_right")
	for i in 90:
		await physics_frame
		if _player.is_dead:
			break
	Input.action_release(&"move_right")
	_check(_player.is_dead, "touching an enemy kills the player")

	# Landing on its head defeats it and bounces the player.
	await create_timer(1.0).timeout  # scene reloads after the death
	_player = current_scene.get_node("Player")
	e1 = current_scene.get_node("Enemy")
	_player.global_position = e1.global_position + Vector2(0, -40)
	_player.velocity = Vector2(0, 150)
	var bounced := false
	for i in 30:
		await physics_frame
		bounced = bounced or _player.velocity.y < -200.0
		if e1.get("is_dead"):
			break
	_check(e1.get("is_dead") and not _player.is_dead, "stomping defeats the enemy and the player survives")
	await physics_frame
	_check(bounced or _player.velocity.y < -200.0, "stomp bounces the player")
	await create_timer(0.8).timeout
	_check(not is_instance_valid(e1), "defeated enemy is removed after its hit animation")

	print("FAILS: ", _fails)
	quit(_fails)
