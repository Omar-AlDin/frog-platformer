extends Control

@export_file("*.tscn") var first_stage: String = "res://scenes/stages/stage_1.tscn"

@onready var restart_button: Button = %RestartButton
@onready var quit_button: Button = %QuitButton
@onready var menu_button: Button = %MenuButton
@onready var stats_label: Label = %Stats

func _ready() -> void:
	GameManager.finish_run()
	stats_label.text = "Fruit %d   Deaths %d   Time %s" % [
		GameManager.get_fruit_count(),
		GameManager.deaths,
		GameManager.format_time(GameManager.run_time),
	]
	restart_button.pressed.connect(_on_restart_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	menu_button.pressed.connect(GameManager.go_to_menu)
	restart_button.grab_focus()

func _on_restart_pressed() -> void:
	GameManager.reset()
	get_tree().change_scene_to_file(first_stage)

func _on_quit_pressed() -> void:
	get_tree().quit()
