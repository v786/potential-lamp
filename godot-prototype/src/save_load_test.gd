extends Node2D

const EXPLORATION_SCENE = preload("res://scenes/dungeon_exploration.tscn")
const SAVE_MANAGER_PATH = "res://src/save_manager.gd"

@onready var status_label = $CanvasLayer/Panel/VBoxContainer/StatusLabel
@onready var save_button = $CanvasLayer/Panel/VBoxContainer/SaveButton
@onready var load_button = $CanvasLayer/Panel/VBoxContainer/LoadButton
@onready var roundtrip_button = $CanvasLayer/Panel/VBoxContainer/RoundtripButton

var save_manager = load(SAVE_MANAGER_PATH).new()
var exploration_instance: Node

func _ready():
	exploration_instance = EXPLORATION_SCENE.instantiate()
	add_child(exploration_instance)
	exploration_instance.position = Vector2.ZERO
	_update_status("Ready: exploration scene loaded.")

func _on_SaveButton_pressed():
	if exploration_instance.has_method("save_game") and exploration_instance.has_method("get_runtime_state"):
		var runtime_state = exploration_instance.call("get_runtime_state")
		exploration_instance.call("save_game")
		var state = save_manager.load_game()
		if state.size() == 0:
			_update_status("Save failed: no state read back.")
			return
		var match_text = _describe_state_match(runtime_state, state)
		_update_status("Saved state. %s" % match_text)
	else:
		_update_status("Error: exploration scene missing save_game() or get_runtime_state().")

func _on_LoadButton_pressed():
	if not save_manager.has_save():
		_update_status("No save file present.")
		return

	var state = save_manager.load_game()
	if state.size() == 0:
		_update_status("Loaded invalid save state.")
		return

	if exploration_instance.has_method("_apply_save_state") and exploration_instance.has_method("get_runtime_state"):
		exploration_instance.call("_apply_save_state", state)
		var loaded_runtime_state = exploration_instance.call("get_runtime_state")
		var match_text = _describe_state_match(state, loaded_runtime_state)
		_update_status("Loaded saved state. %s" % match_text)
	else:
		_update_status("Error: exploration scene missing _apply_save_state() or get_runtime_state().")

func _on_PrintStateButton_pressed():
	var state = save_manager.load_game()
	if state.size() == 0:
		_update_status("No saved state to print.")
		return
	print("=== Serialized Saved State ===")
	print(JSON.stringify(state, "  "))
	_update_status("Printed saved state to console.")

func _on_RoundtripButton_pressed():
	_on_SaveButton_pressed()
	_on_LoadButton_pressed()

func _describe_state_match(state_a: Dictionary, state_b: Dictionary) -> String:
	var player_match = state_a.get("player_position", []) == state_b.get("player_position", [])
	var monster_match = len(state_a.get("monsters", [])) == len(state_b.get("monsters", []))
	var tile_match = state_a.has("tile_grid") and state_b.has("tile_grid") and state_a["tile_grid"] == state_b["tile_grid"]
	return "player=%s monster-count=%d tile-match=%s" % [player_match, len(state_b.get("monsters", [])), tile_match]

func _update_status(message: String) -> void:
	status_label.text = "Status: %s" % message
