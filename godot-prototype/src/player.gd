## Simple Player character for exploration
extends CharacterBody2D

var speed = 100
var renderer: Node2D
var tile_size = 16
var spawner: MonsterSpawner
var encounter_cooldown = 0.0
var last_saved_grid_pos = Vector2(-1, -1)

func _ready():
	renderer = get_parent().get_node("TileMap")
	spawner = get_parent().get_node("MonsterSpawner")
	last_saved_grid_pos = Vector2(int(position.x / tile_size), int(position.y / tile_size))

func _process(delta):
	encounter_cooldown -= delta
	
	var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	if input_dir != Vector2.ZERO:
		# Move in grid-based steps
		var new_pos = position + input_dir.normalized() * speed * delta
		var grid_x = int(new_pos.x / tile_size)
		var grid_y = int(new_pos.y / tile_size)
		
		# Check if target tile is walkable
		if renderer.get_level_generator().is_floor(grid_x, grid_y):
			position = new_pos
			var new_grid_pos = Vector2(grid_x, grid_y)
			if new_grid_pos != last_saved_grid_pos:
				last_saved_grid_pos = new_grid_pos
				if get_parent().has_method("save_game"):
					get_parent().save_game()
	
	# Check for monster collision
	if encounter_cooldown <= 0:
		_check_monster_collision()
	

func _check_monster_collision():
	"""Check if player collided with a monster."""
	var collided_monster = spawner.get_monster_at(position)
	if collided_monster:
		encounter_cooldown = 1.0  # Prevent rapid re-encounters
		_start_combat(collided_monster)

func _start_combat(monster_entity: Node2D):
	"""Transition to combat with an encountered monster."""
	# Create player monster for combat
	var player_monster = Monster.new("player", "You", 50, 14, 10, 10)
	
	# Create enemy monster from the entity
	var enemy_monster = spawner.create_monster_from_entity(monster_entity)
	
	# Store only serializable combat data, not scene references
	get_tree().root.set_meta("player_monster", player_monster)
	get_tree().root.set_meta("enemy_monster", enemy_monster)
	get_tree().root.set_meta("encounter_monster_id", enemy_monster.id)
	get_tree().root.set_meta("encounter_monster_position", monster_entity.position)
	
	# Save current exploration state before switching to combat
	if get_parent().has_method("save_game"):
		get_parent().save_game()
	
	# Change to combat scene
	get_tree().change_scene_to_file("res://scenes/combat_demo.tscn")
