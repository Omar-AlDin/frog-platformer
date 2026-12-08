extends Node
## Autoload "GameManager": run-wide state that survives scene changes.
##
## Fruit picked up in a stage only counts once the stage is finished, so
## dying (which reloads the stage and respawns its fruit) can't farm fruit.

signal level_changed(level_path: String)
signal fruit_changed(total: int)
signal deaths_changed(deaths: int)

const MAIN_MENU := "res://scenes/ui/main_menu.tscn"
const STAGES: Array[String] = [
	"res://scenes/stages/stage_1.tscn",
	"res://scenes/stages/stage_2.tscn",
	"res://scenes/stages/stage_3.tscn",
		"res://scenes/stages/stage_4.tscn"

]

var current_level: String = ""
var banked_fruit := 0
var stage_fruit := 0
var deaths := 0
var run_time := 0.0
var timing := false
var checkpoint_level: String = ""
var checkpoint_position := Vector2.ZERO

func start_level(level_path: String) -> void:
	if level_path != current_level:
		current_level = level_path
		clear_checkpoint()
		level_changed.emit(current_level)
	timing = true
	stage_fruit = 0
	fruit_changed.emit(get_fruit_count())

## Starts a fresh run at STAGES[index].
func start_game(index: int = 0) -> void:
	reset()
	get_tree().change_scene_to_file(STAGES[index])

func go_to_menu() -> void:
	reset()
	get_tree().change_scene_to_file(MAIN_MENU)

func collect_fruit() -> void:
	stage_fruit += 1
	fruit_changed.emit(get_fruit_count())

func register_death() -> void:
	deaths += 1
	deaths_changed.emit(deaths)

func complete_level() -> void:
	banked_fruit += stage_fruit
	stage_fruit = 0

## Stops the run timer, e.g. when the win screen opens.
func finish_run() -> void:
	timing = false

func set_checkpoint(level_path: String, position: Vector2) -> void:
	checkpoint_level = level_path
	checkpoint_position = position

func has_checkpoint(level_path: String) -> bool:
	return checkpoint_level == level_path and not level_path.is_empty()

func clear_checkpoint() -> void:
	checkpoint_level = ""
	checkpoint_position = Vector2.ZERO

func get_fruit_count() -> int:
	return banked_fruit + stage_fruit

func reset() -> void:
	current_level = ""
	banked_fruit = 0
	stage_fruit = 0
	deaths = 0
	run_time = 0.0
	timing = false
	clear_checkpoint()
	fruit_changed.emit(0)
	deaths_changed.emit(0)

func _process(delta: float) -> void:
	if timing:
		run_time += delta

## Formats seconds as m:ss.t
static func format_time(seconds: float) -> String:
	var minutes := floori(seconds / 60.0)
	return "%d:%04.1f" % [minutes, seconds - minutes * 60]
