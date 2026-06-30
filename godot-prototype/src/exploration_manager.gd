extends Node2D

const SAVE_MANAGER_PATH = "res://src/save_manager.gd"

@onready var save_manager = load(SAVE_MANAGER_PATH).new()
@onready var tilemap = $TileMap
@onready var spawner = $MonsterSpawner
@onready var player = $Player
@onready var floor_label = $UI/FloorLabel

var floor_number = 1
var tile_size = 16

func _ready():
	var resume = false
	if get_tree().root.has_meta("resume_save"):
		resume = get_tree().root.get_meta("resume_save")
		get_tree().root.set_meta("resume_save", false)

	if resume and save_manager.has_save():
		var state = save_manager.load_game()
		if state.size() > 0:
			_apply_save_state(state)
			return

	_start_new_game()

func _start_new_game():
	floor_number = 1
	tilemap.regenerate()
	spawner.load_state([])
	var start_pos = tilemap.get_level_generator().find_random_floor()
	player.position = Vector2(start_pos.x, start_pos.y) * tile_size + Vector2(tile_size / 2, tile_size / 2)
	_update_ui()
	save_game()

func _apply_save_state(state: Dictionary):
	floor_number = state.get("floor_number", 1)
	var saved_seed = state.get("seed", -1)
	if state.has("tile_grid"):
		tilemap.load_grid(state["tile_grid"], saved_seed)
	else:
		tilemap.regenerate(saved_seed)
	if state.has("player_position"):
		var saved_pos = state["player_position"]
		player.position = Vector2(saved_pos[0], saved_pos[1])
	spawner.load_state(state.get("monsters", []))
	_update_ui()
	if get_tree().root.has_meta("defeated_monster_id"):
		_handle_defeated_monster()

func get_runtime_state() -> Dictionary:
	return {
		"tile_grid": tilemap.get_level_generator().grid,
		"player_position": [player.position.x, player.position.y],
		"monsters": spawner.save_state(),
	}

func _handle_defeated_monster():
	var defeated_position = get_tree().root.get_meta("defeated_monster_position")
	if defeated_position != null:
		for monster in spawner.spawned_monsters:
			if monster.position.distance_to(defeated_position) < tile_size * 0.5:
				monster.queue_free()
				spawner.spawned_monsters.erase(monster)
				break
	get_tree().root.set_meta("defeated_monster_id", null)
	get_tree().root.set_meta("defeated_monster_position", null)
	save_game()

func save_game():
	var state = {
		"floor_number": floor_number,
		"seed": tilemap.get_level_generator().seed_value,
		"tile_grid": tilemap.get_level_generator().grid,
		"player_position": [player.position.x, player.position.y],
		"monsters": spawner.save_state(),
	}
	save_manager.save_game(state)

func _update_ui():
	floor_label.text = "Floor %d - Exploring..." % floor_number

func delete_save():
	save_manager.clear_save()
	floor_label.text = "No save data found."
