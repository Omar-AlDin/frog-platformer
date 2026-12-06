extends SceneTree

var _fails := 0

func _check(cond: bool, label: String) -> void:
	print(("PASS " if cond else "FAIL ") + label)
	if not cond:
		_fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var main_scene: String = ProjectSettings.get_setting("application/run/main_scene")
	_check(ResourceUID.text_to_id(main_scene) == ResourceLoader.get_resource_uid("res://scenes/ui/main_menu.tscn"), "main scene is the main menu")
	change_scene_to_file("res://scenes/ui/main_menu.tscn")
	await create_timer(0.2).timeout
	var menu := current_scene
	_check(menu.get_node("%PlayButton").has_focus(), "play has focus")
	_check(not menu.get_node("%LevelPanel").visible, "level panel hidden at start")
	menu.get_node("%LevelsButton").pressed.emit()
	await process_frame
	var grid: GridContainer = menu.get_node("%LevelGrid")
	_check(menu.get_node("%LevelPanel").visible and not menu.get_node("%MainPanel").visible, "levels panel shown")
	_check(grid.get_child_count() == 3, "one button per stage (%d)" % grid.get_child_count())
	_check(grid.get_child(0).has_focus(), "first level focused")
	menu.get_node("%BackButton").pressed.emit()
	await process_frame
	_check(menu.get_node("%MainPanel").visible, "back returns to main panel")
	menu.get_node("%LevelsButton").pressed.emit()
	await process_frame
	(grid.get_child(1) as TextureButton).pressed.emit()
	await create_timer(0.3).timeout
	_check(current_scene.scene_file_path.ends_with("stage_2.tscn"), "level 2 button opens stage_2")

	change_scene_to_file("res://scenes/ui/win.tscn")
	await create_timer(0.2).timeout
	current_scene.get_node("%MenuButton").pressed.emit()
	await create_timer(0.2).timeout
	_check(current_scene.scene_file_path.ends_with("main_menu.tscn"), "win screen Main Menu button works")
	current_scene.get_node("%PlayButton").pressed.emit()
	await create_timer(0.2).timeout
	_check(current_scene.scene_file_path.ends_with("stage_1.tscn"), "play opens stage_1")
	print("FAILS: ", _fails)
	quit(_fails)
