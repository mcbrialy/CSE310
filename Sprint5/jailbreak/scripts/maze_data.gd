# MazeData is the RefCounted canonical catalog for all campaign maps.
# It has no scene-node attachment and validates geometry before gameplay starts.
extends RefCounted
class_name MazeData

const TILE_SIZE: int = 64
const LAYOUT: Array[String] = [
	"################", "#P..#.....#....#", "#.#.#.###.#.##.#",
	"#.#...#...#..#.#", "#.#####.###.##.#", "#..............#",
	"#.#####.#.####.#", "#.....#...#...E#", "################"
]

const LEVELS: Array[Dictionary] = [
	{"id": 1, "rows": LAYOUT, "waypoints": [Vector2i(7, 5), Vector2i(9, 5), Vector2i(9, 7), Vector2i(7, 7)], "player": Vector2i(1, 1), "exit": Vector2i(14, 7), "path": 19, "patrol": 8, "junctions": 6},
	{"id": 2, "rows": ["#################", "#..........##..##", "#.##.#####.##.#E#", "#.######G...#...#", "#.##.....##...#.#", "#.#..###....###.#", "###.####.#.#..#.#", "#P..####.#.##.#.#", "####.....#....#.#", "#################"], "waypoints": [Vector2i(8, 3), Vector2i(11, 3), Vector2i(11, 5), Vector2i(8, 5)], "player": Vector2i(1, 7), "exit": Vector2i(15, 2), "path": 21, "patrol": 10, "junctions": 8},
	{"id": 3, "rows": ["##################", "##...........##..#", "#########.##...#.#", "#..........G##...#", "#.##.###.##...#.##", "#####....##.#.#.##", "####..##....#..###", "#E...#...#####..P#", "###.#..#......####", "##################"], "waypoints": [Vector2i(11, 3), Vector2i(11, 6), Vector2i(8, 6), Vector2i(8, 3)], "player": Vector2i(16, 7), "exit": Vector2i(1, 7), "path": 23, "patrol": 12, "junctions": 10},
	{"id": 4, "rows": ["###################", "#E#.....#...#....##", "#...#.###.###.###P#", "#.#..#........###.#", "#.##...###.###....#", "#.##.#.###.....##.#", "#.#.##G....##.#.###", "#.#.###.#####.#...#", "##..###.#####.###.#", "###.....#####.....#", "###################"], "waypoints": [Vector2i(6, 6), Vector2i(10, 6), Vector2i(10, 3), Vector2i(6, 3)], "player": Vector2i(17, 2), "exit": Vector2i(1, 1), "path": 25, "patrol": 14, "junctions": 12},
	{"id": 5, "rows": ["####################", "##..#.#.#......#####", "#.#.#.#.####.#.....#", "#.....#.#.....##.#.#", "#.#####.#.###...##.#", "#.#.......#...#.##.#", "#...#.###.###.#.####", "##.##...#G....#.####", "#P.#.##########...E#", "##...#..........#.##", "####################"], "waypoints": [Vector2i(9, 7), Vector2i(9, 3), Vector2i(13, 3), Vector2i(13, 7)], "player": Vector2i(1, 8), "exit": Vector2i(18, 8), "path": 27, "patrol": 16, "junctions": 14},
	{"id": 6, "rows": ["#####################", "#.#....##.....#...#E#", "#..###...####.#.#.#.#", "##.###.####.#.#.#.#.#", "##.....#......##....#", "##.#.###.#.##....####", "##.#.#...##...#.#####", "##.##..#.##.###.....#", "##....##...G#...###.#", "##.###.#####..#....##", "#P..........##..##..#", "#####################"], "waypoints": [Vector2i(11, 8), Vector2i(11, 6), Vector2i(13, 6), Vector2i(13, 4), Vector2i(8, 4), Vector2i(8, 8)], "player": Vector2i(1, 10), "exit": Vector2i(19, 1), "path": 29, "patrol": 18, "junctions": 16},
	{"id": 7, "rows": ["######################", "#...#.#.....#...#.#..#", "#.##...####...#.#.#.##", "#....##...###.###.#.##", "####.##.##.....G#...##", "#..........####.#.##.#", "#.#.######.####.#....#", "#.#.#....#.####...#.##", "#.#.#.####.####.#..###", "#.#......#......##..##", "#E#.##.#..#.##.####.P#", "######################"], "waypoints": [Vector2i(15, 4), Vector2i(10, 4), Vector2i(10, 9), Vector2i(15, 9)], "player": Vector2i(20, 10), "exit": Vector2i(1, 10), "path": 31, "patrol": 20, "junctions": 18},
	{"id": 8, "rows": ["#######################", "######.........#..##.##", "#P###..#####.#.#.#....#", "#....####.....##.#.##.#", "##.#.####.###..G.#.#.##", "#..#....#....##.##.#..#", "##.####.#.##..#.....#.#", "##.#......#####.#.#.#.#", "##.#.####.......#.#...#", "##.##.....##.#.#.##.#.#", "##.##.###.#..###....###", "##..#...#..#....###..E#", "#######################"], "waypoints": [Vector2i(15, 4), Vector2i(15, 8), Vector2i(9, 8), Vector2i(9, 3), Vector2i(13, 3), Vector2i(13, 4)], "player": Vector2i(1, 2), "exit": Vector2i(21, 11), "path": 33, "patrol": 22, "junctions": 20},
	{"id": 9, "rows": ["########################", "#####.#.......#.......##", "#.......#.#####.#.#.##P#", "#.#.###.##.......#####.#", "###..#.....##.##.#.....#", "##..#.####.##.##.#.#.###", "#.##..#....##.##...#.#.#", "#....##.##.##..#.###.#.#", "##.###...#...###.#...#.#", "##.##..#..##G....#.###.#", "#E....#.#.#.#.###..###.#", "###.##....#......#.....#", "########################"], "waypoints": [Vector2i(12, 9), Vector2i(16, 9), Vector2i(16, 3), Vector2i(10, 3), Vector2i(10, 8), Vector2i(12, 8)], "player": Vector2i(22, 2), "exit": Vector2i(1, 10), "path": 35, "patrol": 24, "junctions": 22},
	{"id": 10, "rows": ["#########################", "#..........#..#.#.###..E#", "#.##.##.##.#.#..#..#..###", "#..#.#..##.#.#.##.#..#..#", "###.#####.........#.###.#", "#.#.......#.####.#..###.#", "#.#####.#.#..#.#...#....#", "#...#.###.#.##.#.###.####", "#.##......#....#.......##", "#....##.#.#####.G#.###.##", "#.##.#..#.......##...#..#", "###..####.####.###.#.####", "#P..#.....#....##..#....#", "#########################"], "waypoints": [Vector2i(16, 9), Vector2i(15, 9), Vector2i(15, 10), Vector2i(9, 10), Vector2i(9, 4), Vector2i(16, 4)], "player": Vector2i(1, 12), "exit": Vector2i(23, 1), "path": 37, "patrol": 26, "junctions": 24}
]

static func tile_to_pixel(col: int, row: int) -> Vector2:
	return Vector2(col * TILE_SIZE + TILE_SIZE / 2.0, row * TILE_SIZE + TILE_SIZE / 2.0)

static func get_level(level_number: int) -> Dictionary:
	return LEVELS[level_number - 1]

static func rows_for(level_number: int) -> Array[String]:
	var source: Array = get_level(level_number)["rows"]
	var result: Array[String] = []
	for row: String in source:
		result.append(row)
	return result

static func find_tile(symbol: String, rows: Array[String] = LAYOUT) -> Vector2i:
	for row: int in range(rows.size()):
		var column: int = rows[row].find(symbol)
		if column >= 0:
			return Vector2i(column, row)
	push_error("MazeData could not find tile symbol: " + symbol)
	return Vector2i(-1, -1)

static func is_walkable(rows: Array[String], tile: Vector2i) -> bool:
	return tile.y >= 0 and tile.y < rows.size() and tile.x >= 0 and tile.x < rows[tile.y].length() and rows[tile.y][tile.x] != "#"

static func shortest_path_steps(rows: Array[String], start: Vector2i, finish: Vector2i) -> int:
	var queue: Array[Vector2i] = [start]
	var distances: Dictionary = {start: 0}
	var directions: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
	while not queue.is_empty():
		var current: Vector2i = queue.pop_front()
		if current == finish:
			return int(distances[current])
		for direction: Vector2i in directions:
			var next: Vector2i = current + direction
			if is_walkable(rows, next) and not distances.has(next):
				distances[next] = int(distances[current]) + 1
				queue.append(next)
	return -1

static func patrol_tiles(rows: Array[String], waypoints: Array[Vector2i]) -> int:
	var covered: Dictionary = {}
	for index: int in range(waypoints.size()):
		var from_tile: Vector2i = waypoints[index]
		var to_tile: Vector2i = waypoints[(index + 1) % waypoints.size()]
		var step: Vector2i = Vector2i(signi(to_tile.x - from_tile.x), signi(to_tile.y - from_tile.y))
		var current: Vector2i = from_tile
		while true:
			covered[current] = true
			if current == to_tile:
				break
			current += step
	return covered.size()

static func junction_count(rows: Array[String]) -> int:
	var count: int = 0
	var directions: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
	for row: int in range(rows.size()):
		for col: int in range(rows[row].length()):
			var tile: Vector2i = Vector2i(col, row)
			if not is_walkable(rows, tile):
				continue
			var neighbors: int = 0
			for direction: Vector2i in directions:
				if is_walkable(rows, tile + direction):
					neighbors += 1
			if neighbors >= 3:
				count += 1
	return count

static func validate_catalog() -> Array[String]:
	var errors: Array[String] = []
	if LEVELS.size() != 10:
		errors.append("catalog-wide: expected level IDs 1-10")
	for level: Dictionary in LEVELS:
		var number: int = int(level["id"])
		var row_source: Array = level["rows"]
		var rows: Array[String] = []
		for source_row: String in row_source:
			rows.append(source_row)
		var player_tile: Vector2i = find_tile("P", rows)
		var exit_tile: Vector2i = find_tile("E", rows)
		if number != LEVELS.find(level) + 1:
			errors.append("level %d: ID ordering mismatch" % number)
		if rows.is_empty() or rows[0].length() < 3:
			errors.append("level %d: invalid dimensions" % number)
		for row: int in range(rows.size()):
			if rows[row].length() != rows[0].length():
				errors.append("level %d: row %d has wrong width" % [number, row])
			for col: int in range(rows[row].length()):
				if rows[row][col] not in ["#", ".", "P", "G", "E"]:
					errors.append("level %d: invalid symbol at (%d,%d)" % [number, col, row])
		if player_tile != Vector2i(level["player"]) or exit_tile != Vector2i(level["exit"]):
			errors.append("level %d: marker coordinate mismatch" % number)
		if _count_symbol(rows, "P") != 1 or _count_symbol(rows, "E") != 1:
			errors.append("level %d: expected one P and one E" % number)
		if number > 1 and _count_symbol(rows, "G") != 1:
			errors.append("level %d: expected one G" % number)
		if not _closed_outer_wall(rows):
			errors.append("level %d: outer wall is not closed" % number)
		var waypoint_source: Array = level["waypoints"]
		var waypoints: Array[Vector2i] = []
		for waypoint: Vector2i in waypoint_source:
			waypoints.append(waypoint)
		if waypoints.size() < 2:
			errors.append("level %d: fewer than two waypoints" % number)
		if number > 1 and waypoints[0] != find_tile("G", rows):
			errors.append("level %d: G does not match waypoint zero" % number)
		for index: int in range(waypoints.size()):
			if not is_walkable(rows, waypoints[index]):
				errors.append("level %d waypoint %d is not walkable" % [number, index])
			var next: Vector2i = waypoints[(index + 1) % waypoints.size()]
			if waypoints[index].x != next.x and waypoints[index].y != next.y:
				errors.append("level %d waypoint %d is not axis aligned" % [number, index])
		if shortest_path_steps(rows, player_tile, exit_tile) != int(level["path"]):
			errors.append("level %d: shortest path metric mismatch" % number)
		if patrol_tiles(rows, waypoints) != int(level["patrol"]):
			errors.append("level %d: patrol metric mismatch" % number)
		if junction_count(rows) != int(level["junctions"]):
			errors.append("level %d: junction metric mismatch" % number)
	return errors

static func _count_symbol(rows: Array[String], symbol: String) -> int:
	var count: int = 0
	for row: String in rows:
		for col: int in range(row.length()):
			count += int(row[col] == symbol)
	return count

static func _closed_outer_wall(rows: Array[String]) -> bool:
	if rows.size() < 2:
		return false
	for col: int in range(rows[0].length()):
		if rows[0][col] != "#" or rows[rows.size() - 1][col] != "#":
			return false
	for row: int in range(rows.size()):
		if rows[row][0] != "#" or rows[row][rows[row].length() - 1] != "#":
			return false
	return true
