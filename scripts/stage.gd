class_name Stage
extends Node2D

## The player dies when its global y goes past this value.
@export var fall_limit: float = 400.0
## World-space rectangle the player camera may show.
@export var camera_limits: Rect2i = Rect2i(0, 0, 640, 360)

func _ready() -> void:
	GameManager.start_level(scene_file_path)
	AudioManager.play_music(&"stage")
