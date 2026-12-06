class_name Checkpoint
extends Area2D
## Touching it sets the stage's respawn point. Survives deaths, cleared when
## a different stage starts.

## Where the player reappears, relative to the checkpoint's origin.
@export var spawn_offset := Vector2(0, 16)

var active := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var level := _level_path()
	if GameManager.has_checkpoint(level) and GameManager.checkpoint_position == respawn_position():
		active = true
		sprite.play("flag_idle")
	else:
		sprite.play("no_flag")

func respawn_position() -> Vector2:
	return global_position + spawn_offset

func _level_path() -> String:
	return owner.scene_file_path if owner else ""

func _on_body_entered(body: Node2D) -> void:
	if active or not body.is_in_group("player"):
		return
	active = true
	GameManager.set_checkpoint(_level_path(), respawn_position())
	AudioManager.play_sfx(&"checkpoint")
	sprite.play("flag_out")
	await sprite.animation_finished
	sprite.play("flag_idle")
