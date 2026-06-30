## Procedural Level Generator
## Uses cellular automata to generate cave-like dungeons
class_name LevelGenerator
extends Node

const WIDTH = 50
const HEIGHT = 40
const FILL_CHANCE = 0.45  # Initial fill percentage for cellular automata
const ITERATIONS = 4  # Smoothing iterations

var grid: Array = []
var seed_value: int = 0

func _init(p_seed: int = 0):
	seed_value = p_seed
	seed(p_seed)
	grid = []

func generate() -> Array[Array]:
	"""Generate a procedural level using cellular automata."""
	_init_grid()
	_cellular_automata()
	_remove_isolated_cells()
	return grid

func _init_grid():
	"""Initialize grid with random fill."""
	grid.clear()
	for y in range(HEIGHT):
		var row: Array = []
		for x in range(WIDTH):
			if randf() < FILL_CHANCE:
				row.append(1)  # Wall
			else:
				row.append(0)  # Floor
		grid.append(row)
	
	# Ensure borders are walls
	for x in range(WIDTH):
		grid[0][x] = 1
		grid[HEIGHT - 1][x] = 1
	for y in range(HEIGHT):
		grid[y][0] = 1
		grid[y][WIDTH - 1] = 1

func _cellular_automata():
	"""Smooth the grid using cellular automata rules."""
	for _i in range(ITERATIONS):
		var new_grid: Array[Array] = []
		for y in range(HEIGHT):
			var row: Array = []
			for x in range(WIDTH):
				var neighbors = _count_neighbors(x, y)
				# If more than 4 neighbors are walls, make this a wall
				if neighbors > 4:
					row.append(1)
				else:
					row.append(0)
			new_grid.append(row)
		grid = new_grid

func _count_neighbors(x: int, y: int) -> int:
	"""Count wall neighbors in a 3x3 area."""
	var count = 0
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			if dx == 0 and dy == 0:
				continue
			var nx = x + dx
			var ny = y + dy
			if nx >= 0 and nx < WIDTH and ny >= 0 and ny < HEIGHT:
				count += grid[ny][nx]
	return count

func _remove_isolated_cells():
	"""Remove small isolated pockets of floors."""
	var visited: Array[Array] = []
	for y in range(HEIGHT):
		var row: Array = []
		for x in range(WIDTH):
			row.append(false)
		visited.append(row)
	
	# Find all floor regions
	for y in range(HEIGHT):
		for x in range(WIDTH):
			if grid[y][x] == 0 and not visited[y][x]:
				var region_size = _flood_fill_count_iterative(x, y, visited)
				# If region is tiny, fill it with walls
				if region_size < 20:
					_flood_fill_walls_iterative(x, y)

func _flood_fill_count_iterative(start_x: int, start_y: int, visited: Array[Array]) -> int:
	"""Count floor tiles in a connected region using iterative BFS."""
	var queue = [[start_x, start_y]]
	var count = 0
	
	while queue.size() > 0:
		var pos = queue.pop_front()
		var x = pos[0]
		var y = pos[1]
		
		if x < 0 or x >= WIDTH or y < 0 or y >= HEIGHT:
			continue
		if visited[y][x] or grid[y][x] == 1:
			continue
		
		visited[y][x] = true
		count += 1
		
		# Add neighbors to queue
		queue.append([x + 1, y])
		queue.append([x - 1, y])
		queue.append([x, y + 1])
		queue.append([x, y - 1])
	
	return count

func _flood_fill_walls_iterative(start_x: int, start_y: int):
	"""Fill a region with walls using iterative BFS."""
	var queue = [[start_x, start_y]]
	
	while queue.size() > 0:
		var pos = queue.pop_front()
		var x = pos[0]
		var y = pos[1]
		
		if x < 0 or x >= WIDTH or y < 0 or y >= HEIGHT:
			continue
		if grid[y][x] == 1:
			continue
		
		grid[y][x] = 1
		
		# Add neighbors to queue
		queue.append([x + 1, y])
		queue.append([x - 1, y])
		queue.append([x, y + 1])
		queue.append([x, y - 1])

func find_random_floor() -> Vector2i:
	"""Find a random floor tile for spawning."""
	var attempts = 0
	while attempts < 100:
		var x = randi() % WIDTH
		var y = randi() % HEIGHT
		if grid[y][x] == 0:
			return Vector2i(x, y)
		attempts += 1
	return Vector2i(WIDTH / 2, HEIGHT / 2)

func is_floor(x: int, y: int) -> bool:
	"""Check if a tile is floor."""
	if x < 0 or x >= WIDTH or y < 0 or y >= HEIGHT:
		return false
	return grid[y][x] == 0

func get_tile(x: int, y: int) -> int:
	"""Get tile value (0=floor, 1=wall)."""
	if x < 0 or x >= WIDTH or y < 0 or y >= HEIGHT:
		return 1
	return grid[y][x]
