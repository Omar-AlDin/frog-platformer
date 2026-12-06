extends Area2D
## Bounces the player up when they land on it from above.

@export var bounce_velocity := 450.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	sprite.play("idle")
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	var player := body as Player
	if player.velocity.y < 0.0 or player.global_position.y > global_position.y:
		return
	player.bounce(bounce_velocity)
	AudioManager.play_sfx(&"bounce")
	sprite.play("jump")
	await sprite.animation_finished
	sprite.play("idle")
