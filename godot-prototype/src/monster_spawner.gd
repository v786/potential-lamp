## MonsterSpawner - Loads JSON and spawns monsters on dungeon floor
class_name MonsterSpawner
extends Node2D

const MONSTER_DATA_PATH = "res://content/monsters.json"
const TILE_SIZE = 16
const MONSTERS_PER_FLOOR = 5

var level_gen: LevelGenerator
var spawned_monsters: Array = []
var monster_data: Array = []

func _ready():
	level_gen = get_parent().get_node("TileMap").get_level_generator()
	_load_monster_data()
	_spawn_monsters()

func _load_monster_data():
	"""Load monster data from JSON file."""
	if not ResourceLoader.exists(MONSTER_DATA_PATH):
		print("WARNING: Monster data file not found at ", MONSTER_DATA_PATH)
		# Create dummy data for testing
		monster_data = [
			{"id": "m001", "name": "Bramblepup", "hp": 40, "atk": 12, "def": 10, "spd": 8},
			{"id": "m002", "name": "Cinderwisp", "hp": 30, "atk": 16, "def": 8, "spd": 12}
		]
		return
	
	var file = FileAccess.open(MONSTER_DATA_PATH, FileAccess.READ)
	if file:
		var json_str = file.get_as_text()
		var json = JSON.new()
		var result = json.parse_string(json_str)
		if result is Array:
			monster_data = []
			for monster in result:
				if monster.has("baseStats"):
					monster_data.append({
						"id": monster.get("id", ""),
						"name": monster.get("name", "Monster"),
						"hp": monster["baseStats"].get("hp", 30),
						"atk": monster["baseStats"].get("atk", 10),
						"def": monster["baseStats"].get("def", 5),
						"spd": monster["baseStats"].get("spd", 8)
					})
				else:
					monster_data.append(monster)
		else:
			print("Failed to parse monster JSON")
	else:
		print("Could not open monster data file")

func _spawn_monsters():
	"""Spawn random monsters on the dungeon floor."""
	for _i in range(MONSTERS_PER_FLOOR):
		var spawn_pos = level_gen.find_random_floor()
		
		# Skip if too close to center (player spawn area)
		if spawn_pos.distance_to(Vector2i(level_gen.WIDTH / 2, level_gen.HEIGHT / 2)) < 5:
			continue
		
		# Pick random monster template
		if monster_data.is_empty():
			continue
		
		var template = monster_data[randi() % monster_data.size()]
		var monster = _create_monster_entity(spawn_pos, template)
		spawned_monsters.append(monster)

func _create_monster_entity(grid_pos: Vector2i, template: Dictionary) -> Node2D:
	"""Create a visual monster entity at grid position."""
	var monster = Node2D.new()
	monster.name = template.get("name", "Monster")
	monster.position = Vector2(grid_pos) * TILE_SIZE + Vector2(TILE_SIZE / 2, TILE_SIZE / 2)
	
	# Store monster data on the node
	monster.set_meta("monster_id", template.get("id", ""))
	monster.set_meta("monster_name", template.get("name", ""))
	monster.set_meta("monster_hp", template.get("hp", 30))
	monster.set_meta("monster_atk", template.get("atk", 10))
	monster.set_meta("monster_def", template.get("def", 5))
	monster.set_meta("monster_spd", template.get("spd", 8))
	
	# Create visual representation
	var sprite = ColorRect.new()
	sprite.size = Vector2(TILE_SIZE * 0.8, TILE_SIZE * 0.8)
	sprite.position = Vector2(-TILE_SIZE * 0.4, -TILE_SIZE * 0.4)
	sprite.color = Color(1, 0.5, 0)  # Orange color for monsters
	monster.add_child(sprite)
	
	# Create collision area
	var area = Area2D.new()
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.extents = Vector2(TILE_SIZE * 0.4, TILE_SIZE * 0.4)
	collision.shape = shape
	area.add_child(collision)
	area.set_meta("monster_ref", monster)
	monster.add_child(area)
	
	add_child(monster)
	return monster

func get_monster_at(position: Vector2) -> Node2D:
	"""Find a monster near the given position."""
	for monster in spawned_monsters:
		if monster.position.distance_to(position) < TILE_SIZE:
			return monster
	return null

func create_monster_from_entity(entity: Node2D) -> Monster:
	"""Convert a spawned entity into a Monster object for combat."""
	var m = Monster.new(
		entity.get_meta("monster_id"),
		entity.get_meta("monster_name"),
		entity.get_meta("monster_hp"),
		entity.get_meta("monster_atk"),
		entity.get_meta("monster_def"),
		entity.get_meta("monster_spd")
	)
	return m

func save_state() -> Array:
	var saved = []
	for monster in spawned_monsters:
		saved.append({
			"id": monster.get_meta("monster_id"),
			"name": monster.get_meta("monster_name"),
			"hp": monster.get_meta("monster_hp"),
			"atk": monster.get_meta("monster_atk"),
			"def": monster.get_meta("monster_def"),
			"spd": monster.get_meta("monster_spd"),
			"position": [monster.position.x, monster.position.y]
		})
	return saved

func load_state(saved_monsters: Array) -> void:
	# Clear current monsters before loading saved state.
	for monster in spawned_monsters:
		if monster and monster.is_inside_tree():
			monster.queue_free()
	spawned_monsters.clear()

	if saved_monsters.size() > 0:
		for monster_data in saved_monsters:
			var position = monster_data["position"]
			var entity = _create_monster_entity(
				Vector2i(int(position[0] / TILE_SIZE), int(position[1] / TILE_SIZE)),
				{
					"id": monster_data["id"],
					"name": monster_data["name"],
					"hp": monster_data["hp"],
					"atk": monster_data["atk"],
					"def": monster_data["def"],
					"spd": monster_data["spd"]
				}
			)
			entity.position = Vector2(position[0], position[1])
			spawned_monsters.append(entity)
	else:
		_spawn_monsters()
