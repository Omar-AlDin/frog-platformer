class_name Mover
extends RefCounted
## Shared back-and-forth motion for traps and platforms.

## Moves node to start + travel and back forever. Does nothing if travel is zero.
static func ping_pong(node: Node2D, travel: Vector2, seconds_one_way: float) -> void:
	if travel == Vector2.ZERO or seconds_one_way <= 0.0:
		return
	var start := node.position
	var tween := node.create_tween().set_loops()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(node, "position", start + travel, seconds_one_way)
	tween.tween_property(node, "position", start, seconds_one_way)
