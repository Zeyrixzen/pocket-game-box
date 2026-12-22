extends Node
## Autoload "SaveManager": keeps all progress in one JSON file in user://.
##
## File layout: { "save_version": 1, "games": { "<game id>": { "<key>": value } } }
##
## When the layout changes: raise SAVE_VERSION and add a step to _migrate() that
## turns the previous layout into the new one. Never remove an old step, because
## a phone may jump several app versions at once.
## Numbers come back from JSON as float, so wrap whole numbers in int().

const SAVE_VERSION := 1
const FILE_NAME := "save.json"
const BACKUP_NAME := "save.backup.json"
const DAMAGED_NAME := "save.damaged.json"
const TEMP_NAME := "save.tmp.json"

## Folder for the save files. Only the tests change this.
var save_dir := "user://"

## True when the save was written by a newer app version. It is then never
## overwritten, so going back to an older app cannot destroy progress.
var is_read_only := false

var _data := {}


func _ready() -> void:
	load_save()


func get_value(game_id: String, key: String, default_value: Variant = null) -> Variant:
	var game: Dictionary = _data["games"].get(game_id, {})
	return game.get(key, default_value)


## Stores the value and writes it to disk right away, because iOS can end an app
## at any time without warning. Returns false if it could not be written.
func set_value(game_id: String, key: String, value: Variant) -> bool:
	if not _data["games"].has(game_id):
		_data["games"][game_id] = {}
	_data["games"][game_id][key] = value
	return _write_save()


func load_save() -> void:
	is_read_only = false
	_data = _read_file(_path(FILE_NAME))
	if _data.is_empty():
		if FileAccess.file_exists(_path(FILE_NAME)):
			push_warning("The save file is damaged. It was set aside and the backup is used.")
			DirAccess.rename_absolute(_path(FILE_NAME), _path(DAMAGED_NAME))
		_data = _read_file(_path(BACKUP_NAME))
	if _data.is_empty():
		_data = {"save_version": SAVE_VERSION, "games": {}}

	if int(_data["save_version"]) > SAVE_VERSION:
		push_warning("The save comes from a newer app version. It will not be changed.")
		is_read_only = true
	else:
		_migrate()


## Brings an older save up to SAVE_VERSION, one version at a time.
func _migrate() -> void:
	# Example for later:
	# if int(_data["save_version"]) == 1:
	#     ...change _data from layout 1 to layout 2...
	#     _data["save_version"] = 2
	pass


## Writes to a temporary file first and then swaps it in, so a crash or an empty
## battery in the middle of saving cannot leave a half-written save behind.
func _write_save() -> bool:
	if is_read_only:
		return false

	var file := FileAccess.open(_path(TEMP_NAME), FileAccess.WRITE)
	if file == null:
		push_error("Could not open the save file: %s" % error_string(FileAccess.get_open_error()))
		return false
	var written := file.store_string(JSON.stringify(_data, "\t"))
	file.close()
	if not written:
		push_error("Could not write the save file.")
		return false

	if FileAccess.file_exists(_path(FILE_NAME)):
		DirAccess.copy_absolute(_path(FILE_NAME), _path(BACKUP_NAME))
	var error := DirAccess.rename_absolute(_path(TEMP_NAME), _path(FILE_NAME))
	if error != OK:
		push_error("Could not replace the save file: %s" % error_string(error))
		return false
	return true


## Returns the saved data, or an empty dictionary if the file is missing or damaged.
func _read_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		return {}
	if not json.data is Dictionary:
		return {}
	var data: Dictionary = json.data
	if not data.get("save_version") is float or not data.get("games") is Dictionary:
		return {}
	return data


func _path(file_name: String) -> String:
	return save_dir.path_join(file_name)
