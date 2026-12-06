extends Control

@export_file("*.tscn") var first_stage: String = "res://scenes/stages/stage_1.tscn"

@onready var restart_button: Button = %RestartButton
@onready var quit_button: Button = %QuitButton

func _ready() -> void:
	restart_button.pressed.connect(_on_restart_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	restart_button.grab_focus()

func _on_restart_pressed() -> void:
	GameManager.reset()
	get_tree().change_scene_to_file(first_stage)

func _on_quit_pressed() -> void:
	get_tree().quit()
