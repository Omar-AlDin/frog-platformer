extends Control

const LEVEL_ICON := "res://assets/Menu/Levels/%02d.png"

@onready var main_panel: Control = %MainPanel
@onready var level_panel: Control = %LevelPanel
@onready var level_grid: GridContainer = %LevelGrid
@onready var play_button: Button = %PlayButton
@onready var levels_button: Button = %LevelsButton
@onready var quit_button: Button = %QuitButton
@onready var back_button: Button = %BackButton

func _ready() -> void:
	play_button.pressed.connect(GameManager.start_game.bind(0))
	levels_button.pressed.connect(_show_levels)
	quit_button.pressed.connect(_on_quit_pressed)
	back_button.pressed.connect(_show_main)
	_build_level_buttons()
	AudioManager.play_music(&"menu")
	for button: Button in [play_button, levels_button, quit_button, back_button]:
		button.pressed.connect(AudioManager.play_sfx.bind(&"click"))
	_show_main()

## One button per entry in GameManager.STAGES, so new stages show up here.
func _build_level_buttons() -> void:
	for i in GameManager.STAGES.size():
		var button := TextureButton.new()
		button.name = "Level%d" % (i + 1)
		button.texture_normal = load(LEVEL_ICON % (i + 1))
		button.ignore_texture_size = true
		button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		button.custom_minimum_size = Vector2(38, 34)
		button.focus_mode = Control.FOCUS_ALL
		button.pressed.connect(AudioManager.play_sfx.bind(&"click"))
		button.pressed.connect(GameManager.start_game.bind(i))
		level_grid.add_child(button)

func _show_main() -> void:
	level_panel.hide()
	main_panel.show()
	play_button.grab_focus()

func _show_levels() -> void:
	main_panel.hide()
	level_panel.show()
	(level_grid.get_child(0) as Control).grab_focus()

func _on_quit_pressed() -> void:
	get_tree().quit()
