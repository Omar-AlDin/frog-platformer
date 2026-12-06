extends Area2D
## Spinning saw: kills the player on touch. Set travel to make it patrol.

## Offset from the start position to patrol to. Zero keeps it still.
@export var travel := Vector2.ZERO
## Seconds to go from one end to the other.
@export var seconds_one_way := 2.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	sprite.play("on")
	body_entered.connect(_on_body_entered)
	Mover.ping_pong(self, travel, seconds_one_way)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		(body as Player).die()
