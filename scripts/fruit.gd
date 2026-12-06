extends Area2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	sprite.play("default")
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		set_deferred("monitoring", false)
		GameManager.collect_fruit()
		AudioManager.play_sfx(&"fruit", 0.1)
		sprite.play("collected")
		await sprite.animation_finished
		queue_free()
