extends SceneTree
## Automatic checks. Run with:
##   godot --headless --path . --script res://tests/run_tests.gd
## Uses its own save folder, so real progress is never touched.

const TEST_DIR := "user://test_saves"

var _failures := 0
var _saves: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_saves = root.get_node("SaveManager")
	_saves.save_dir = TEST_DIR
	_test_saving()
	_test_damaged_save()
	_test_newer_save()
	await _test_app_scene()
	_reset()
	DirAccess.remove_absolute(TEST_DIR)
	print("All tests passed." if _failures == 0 else "%d check(s) FAILED." % _failures)
	quit(0 if _failures == 0 else 1)


func _test_saving() -> void:
	_reset()
	_check(_saves.get_value("a", "n", 5) == 5, "a missing value gives the default")
	_check(_saves.set_value("a", "n", 7), "saving works")
	_check(_saves.set_value("b", "n", 1), "saving a second game works")
	_saves.load_save()
	_check(int(_saves.get_value("a", "n")) == 7, "a value survives a restart")
	_check(int(_saves.get_value("b", "n")) == 1, "games do not overwrite each other")


func _test_damaged_save() -> void:
	_reset()
	_saves.set_value("a", "n", 1)
	_saves.set_value("a", "n", 2)
	_write(_saves.FILE_NAME, "{ half a fi")
	_saves.load_save()
	_check(int(_saves.get_value("a", "n")) == 1, "a damaged save falls back to the backup")
	_check(_exists(_saves.DAMAGED_NAME), "the damaged save is kept")
	_saves.set_value("a", "n", 3)
	_saves.load_save()
	_check(int(_saves.get_value("a", "n")) == 3, "saving works again afterwards")


func _test_newer_save() -> void:
	_reset()
	var newer := '{"save_version": 999, "games": {"a": {"n": 42}}}'
	_write(_saves.FILE_NAME, newer)
	_saves.load_save()
	_check(int(_saves.get_value("a", "n")) == 42, "a newer save can still be read")
	_check(not _saves.set_value("a", "n", 0), "a newer save is not overwritten")
	_check(_read(_saves.FILE_NAME) == newer, "the newer save file is unchanged")


func _test_app_scene() -> void:
	_reset()
	var app := await _open_app()
	_check(app.get_node("%CounterLabel").text == "0", "the counter starts at 0")
	var version: String = ProjectSettings.get_setting("application/config/version")
	_check(version in app.get_node("%VersionLabel").text, "the version is shown")
	app.get_node("%TapButton").pressed.emit()
	app.get_node("%TapButton").pressed.emit()
	_check(app.get_node("%CounterLabel").text == "2", "tapping raises the counter")
	app.free()

	_saves.load_save()
	app = await _open_app()
	_check(app.get_node("%CounterLabel").text == "2", "the counter survives a restart")
	app.free()


func _open_app() -> Node:
	var app: Node = load("res://games/test_app/test_app.tscn").instantiate()
	root.add_child(app)
	await process_frame
	return app


## Starts with an empty save folder.
func _reset() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	for file_name in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(TEST_DIR.path_join(file_name))
	_saves.load_save()


func _write(file_name: String, text: String) -> void:
	var file := FileAccess.open(TEST_DIR.path_join(file_name), FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _read(file_name: String) -> String:
	return FileAccess.get_file_as_string(TEST_DIR.path_join(file_name))


func _exists(file_name: String) -> bool:
	return FileAccess.file_exists(TEST_DIR.path_join(file_name))


func _check(passed: bool, description: String) -> void:
	print("  %s  %s" % ["ok  " if passed else "FAIL", description])
	if not passed:
		_failures += 1
