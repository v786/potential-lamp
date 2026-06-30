class_name SaveManager
extends Node

const GAME_NAME := "MonsterHunt"
const SAVE_FILE_NAME := "savegame.json"

func _get_save_path() -> String:
	var documents_dir = OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
	var save_dir = documents_dir.path_join(GAME_NAME)
	DirAccess.make_dir_recursive_absolute(save_dir)
	return save_dir.path_join(SAVE_FILE_NAME)

func save_game(state: Dictionary) -> bool:
	var save_path = _get_save_path()
	print("SaveManager: saving to ", save_path)
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(state))
		file.close()
		return true
	return false

func load_game() -> Dictionary:
	var save_path = _get_save_path()
	if not FileAccess.file_exists(save_path):
		return {}
	var file = FileAccess.open(save_path, FileAccess.READ)
	if file:
		var json_text = file.get_as_text()
		file.close()
		if json_text.strip_edges() == "":
			return {}
		var parse = JSON.parse_string(json_text)
		if parse is Dictionary:
			if parse.has("error") and parse.has("result"):
				var error_code = parse.get("error", ERR_FILE_EOF)
				var result = parse.get("result", {})
				if error_code == OK and result is Dictionary:
					return result
			return parse
	return {}

func has_save() -> bool:
	return FileAccess.file_exists(_get_save_path())

func clear_save() -> void:
	var save_path = _get_save_path()
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path)
