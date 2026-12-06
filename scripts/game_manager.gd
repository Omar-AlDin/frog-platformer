extends Node
## Autoload "GameManager": run-wide state that survives scene changes.
##
## Fruit picked up in a stage only counts once the stage is finished, so
## dying (which reloads the stage and respawns its fruit) can't farm fruit.

signal level_changed(level_path: String)
signal fruit_changed(total: int)
signal deaths_changed(deaths: int)

var current_level: String = ""
var banked_fruit := 0
var stage_fruit := 0
var deaths := 0

func start_level(level_path: String) -> void:
	if level_path != current_level:
		current_level = level_path
		level_changed.emit(current_level)
	stage_fruit = 0
	fruit_changed.emit(get_fruit_count())

func collect_fruit() -> void:
	stage_fruit += 1
	fruit_changed.emit(get_fruit_count())

func register_death() -> void:
	deaths += 1
	deaths_changed.emit(deaths)

func complete_level() -> void:
	banked_fruit += stage_fruit
	stage_fruit = 0

func get_fruit_count() -> int:
	return banked_fruit + stage_fruit

func reset() -> void:
	current_level = ""
	banked_fruit = 0
	stage_fruit = 0
	deaths = 0
	fruit_changed.emit(0)
	deaths_changed.emit(0)
