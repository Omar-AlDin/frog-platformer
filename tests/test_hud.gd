extends SceneTree

var _fails := 0

func _check(cond: bool, label: String) -> void:
	print(("PASS " if cond else "FAIL ") + label)
	if not cond:
		_fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var gm := root.get_node("GameManager")
	change_scene_to_file("res://scenes/stages/stage_1.tscn")
	await create_timer(0.6).timeout
	var hud := current_scene.get_node("HUD")
	_check(hud is CanvasLayer, "stage has HUD")
	_check(gm.run_time > 0.3, "timer runs in a stage (%.2f)" % gm.run_time)
	var player: Node2D = current_scene.get_node("Player")
	player.global_position = current_scene.get_node("Fruit").global_position
	await create_timer(0.1).timeout
	_check(hud.get_node("%FruitLabel").text == "x 1", "fruit label updates (%s)" % hud.get_node("%FruitLabel").text)
	player.die()
	await create_timer(0.9).timeout
	hud = current_scene.get_node("HUD")
	_check(hud.get_node("%DeathsLabel").text == "Deaths 1", "deaths label survives reload (%s)" % hud.get_node("%DeathsLabel").text)
	_check(hud.get_node("%TimeLabel").text != "0:00.0", "time label shows run time (%s)" % hud.get_node("%TimeLabel").text)
	_check(gm.format_time(75.25) == "1:15.2" or gm.format_time(75.25) == "1:15.3", "format_time (%s)" % gm.format_time(75.25))
	change_scene_to_file("res://scenes/ui/win.tscn")
	await create_timer(0.2).timeout
	var t: float = gm.run_time
	await create_timer(0.3).timeout
	_check(not gm.timing and gm.run_time == t, "timer stops on win screen")
	_check(current_scene.get_node("%Stats").text.begins_with("Fruit 0   Deaths 1"), "win stats (%s)" % current_scene.get_node("%Stats").text)
	print("FAILS: ", _fails)
	quit(_fails)
