## Visual Dungeon Renderer using ColorRects
extends Node2D

var level_gen: LevelGenerator
var tile_size = 16
var tiles: Node2D
var floor_color = Color(0.2, 0.2, 0.25)
var wall_color = Color(0.6, 0.6, 0.65)

func _ready():
	# Create and generate level
	level_gen = LevelGenerator.new(randi())
	level_gen.generate()
	_build_tiles(level_gen.grid)

func _build_tiles(grid: Array) -> void:
	# Create a container for tiles
	if tiles:
		tiles.queue_free()
	tiles = Node2D.new()
	add_child(tiles)

	for y in range(grid.size()):
		for x in range(grid[y].size()):
			var tile = ColorRect.new()
			tile.size = Vector2(tile_size, tile_size)
			tile.position = Vector2(x * tile_size, y * tile_size)
			
			if grid[y][x] == 1:
				# Wall
				tile.color = wall_color
			else:
				# Floor
				tile.color = floor_color
			
			tiles.add_child(tile)

func get_level_generator() -> LevelGenerator:
	return level_gen

func regenerate(seed_val: int = -1):
	"""Regenerate the level with a new seed."""
	if seed_val == -1:
		seed_val = randi()
	level_gen = LevelGenerator.new(seed_val)
	level_gen.generate()
	_build_tiles(level_gen.grid)

func load_grid(grid: Array, seed_val: int = 0) -> void:
	"""Load a saved dungeon grid and render it exactly."""
	if not level_gen:
		level_gen = LevelGenerator.new(seed_val)
	level_gen.grid = grid.duplicate(true)
	level_gen.seed_value = seed_val
	_build_tiles(grid.duplicate(true))
