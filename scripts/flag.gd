extends Area2D

@export var next_stage: PackedScene

func _ready() -> void:
	$AnimatedSprite2D.play("default")
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and next_stage:
		GameManager.complete_level()
		AudioManager.play_sfx(&"flag")
		get_tree().call_deferred("change_scene_to_packed", next_stage)
