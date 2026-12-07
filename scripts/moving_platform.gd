extends AnimatableBody2D
## One-way platform that moves back and forth and carries the player.

## Offset from the start position to move to. Zero keeps it still.
@export var travel := Vector2(64, 0)
## Seconds to go from one end to the other.
@export var seconds_one_way := 2.0

func _ready() -> void:
	($AnimatedSprite2D as AnimatedSprite2D).play("on")
	Mover.ping_pong(self, travel, seconds_one_way)
