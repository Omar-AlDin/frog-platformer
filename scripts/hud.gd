extends CanvasLayer

@onready var fruit_label: Label = %FruitLabel
@onready var deaths_label: Label = %DeathsLabel
@onready var time_label: Label = %TimeLabel

func _ready() -> void:
	GameManager.fruit_changed.connect(_on_fruit_changed)
	GameManager.deaths_changed.connect(_on_deaths_changed)
	_on_fruit_changed(GameManager.get_fruit_count())
	_on_deaths_changed(GameManager.deaths)

func _process(_delta: float) -> void:
	time_label.text = GameManager.format_time(GameManager.run_time)

func _on_fruit_changed(total: int) -> void:
	fruit_label.text = "x %d" % total

func _on_deaths_changed(deaths: int) -> void:
	deaths_label.text = "Deaths %d" % deaths
