# Moves the Guard CharacterBody2D through patrol and visibility-based chase states.
# Chase uses unscaled gameplay coordinates, wall-only raycasts, and grid BFS.
extends CharacterBody2D
class_name Guard

signal caught_player

@export var speed: float = 100.0
var waypoints: Array[Vector2] = []
var current_waypoint_index: int = 1
const ARRIVAL_TOLERANCE: float = 4.0
const CHASE_MEMORY_BASE_SECONDS: float = 0.5
const CHASE_MEMORY_INCREMENT_SECONDS: float = 0.1
enum State { PATROL, CHASE }
var state: State = State.PATROL
var level_number: int = 1
var chase_enabled: bool = false
var last_visible_tile: Vector2i = Vector2i(-1, -1)
var chase_segment_target: Vector2i = Vector2i(-1, -1)
var return_waypoint_index: int = 0
var memory_elapsed: float = 0.0
var returning: bool = false
@onready var sprite: Sprite2D = $Sprite2D
@onready var catch_zone: Area2D = $CatchZone
@onready var player: Player = get_parent().get_node("Player")

func _ready() -> void:
	sprite.texture = _make_solid_texture()
	sprite.scale = Vector2(40.0, 40.0)
	sprite.modulate = Color("#d62828")
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	catch_zone.body_entered.connect(_on_catch_zone_body_entered)

func configure(selected_level: int) -> void:
	level_number = selected_level
	chase_enabled = level_number >= 5
	var definition: Dictionary = MazeData.get_level(level_number)
	var waypoint_source: Array = definition["waypoints"]
	var waypoint_tiles: Array[Vector2i] = []
	for waypoint: Vector2i in waypoint_source:
		waypoint_tiles.append(waypoint)
	waypoints.clear()
	for tile: Vector2i in waypoint_tiles:
		waypoints.append(MazeData.tile_to_pixel(tile.x, tile.y))
	current_waypoint_index = 1
	state = State.PATROL
	return_waypoint_index = 0
	memory_elapsed = 0.0
	returning = false
	last_visible_tile = Vector2i(-1, -1)
	chase_segment_target = Vector2i(-1, -1)
	position = waypoints[0]

func _get_chase_memory_seconds() -> float:
	var chase_level_index: int = maxi(level_number - 5, 0)
	return CHASE_MEMORY_BASE_SECONDS + float(chase_level_index) * CHASE_MEMORY_INCREMENT_SECONDS

func _physics_process(delta: float) -> void:
	if chase_enabled and get_tree().paused == false:
		_update_chase(delta)
	_update_patrol_progress()
	_move_toward(_get_target_position(), delta)

func _get_target_position() -> Vector2:
	match state:
		State.PATROL:
			return _get_patrol_step_position()
		State.CHASE:
			if chase_segment_target != Vector2i(-1, -1):
				return MazeData.tile_to_pixel(chase_segment_target.x, chase_segment_target.y)
			if returning:
				return waypoints[return_waypoint_index]
			return position
	return waypoints[0]

func _get_patrol_step_position() -> Vector2:
	var start_tile: Vector2i = _current_tile()
	var target_tile: Vector2i = _waypoint_tile(current_waypoint_index)
	if start_tile == target_tile:
		return waypoints[current_waypoint_index]
	var next_tile: Vector2i = _next_path_step(start_tile, target_tile)
	if next_tile == Vector2i(-1, -1):
		return waypoints[current_waypoint_index]
	return MazeData.tile_to_pixel(next_tile.x, next_tile.y)

func _move_toward(target: Vector2, delta: float) -> void:
	var to_target: Vector2 = target - position
	var distance: float = to_target.length()
	if distance < 0.001 or delta <= 0.0:
		velocity = Vector2.ZERO
	else:
		var step_speed: float = minf(speed, distance / delta)
		velocity = to_target / distance * step_speed
		# Guard routes are validated tile-to-tile, so direct movement avoids
		# CharacterBody2D corner resolution trapping it against wall edges.
		position = position.move_toward(target, step_speed * delta)

func _update_patrol_progress() -> void:
	if state != State.PATROL:
		return
	if position.distance_to(waypoints[current_waypoint_index]) <= ARRIVAL_TOLERANCE:
		position = waypoints[current_waypoint_index]
		current_waypoint_index = (current_waypoint_index + 1) % waypoints.size()

func _update_chase(delta: float) -> void:
	_snap_to_chase_segment()
	var visible: bool = _can_see_player()
	if visible:
		# Regaining sight always cancels the return-to-patrol route and resumes chase.
		if returning:
			returning = false
			chase_segment_target = Vector2i(-1, -1)
		if state == State.PATROL:
			_update_patrol_progress()
			return_waypoint_index = current_waypoint_index
			state = State.CHASE
			returning = false
			chase_segment_target = _current_tile() if not _at_tile_center() else Vector2i(-1, -1)
		last_visible_tile = _current_player_tile()
		memory_elapsed = 0.0
		if not returning and (_at_tile_center() or chase_segment_target == Vector2i(-1, -1)):
			chase_segment_target = _next_path_step(_current_tile(), last_visible_tile)
		return
	if state != State.CHASE:
		return
	if not returning:
		memory_elapsed += delta
		if memory_elapsed >= _get_chase_memory_seconds():
			returning = true
			chase_segment_target = Vector2i(-1, -1)
	if returning:
		var return_tile: Vector2i = _waypoint_tile(return_waypoint_index)
		if _current_tile() == return_tile or position.distance_to(waypoints[return_waypoint_index]) <= ARRIVAL_TOLERANCE:
			state = State.PATROL
			current_waypoint_index = (return_waypoint_index + 1) % waypoints.size()
			returning = false
			memory_elapsed = 0.0
			last_visible_tile = Vector2i(-1, -1)
			chase_segment_target = Vector2i(-1, -1)
			return
		if chase_segment_target == Vector2i(-1, -1) or position.distance_to(MazeData.tile_to_pixel(chase_segment_target.x, chase_segment_target.y)) <= ARRIVAL_TOLERANCE:
			chase_segment_target = _next_path_step(_current_tile(), return_tile)
	else:
		if _current_tile() != last_visible_tile and (chase_segment_target == Vector2i(-1, -1) or position.distance_to(MazeData.tile_to_pixel(chase_segment_target.x, chase_segment_target.y)) <= ARRIVAL_TOLERANCE):
			chase_segment_target = _next_path_step(_current_tile(), last_visible_tile)
	if returning and chase_segment_target == Vector2i(-1, -1):
		state = State.PATROL
		current_waypoint_index = (return_waypoint_index + 1) % waypoints.size()
		returning = false
		memory_elapsed = 0.0
		last_visible_tile = Vector2i(-1, -1)

func _snap_to_chase_segment() -> void:
	if chase_segment_target == Vector2i(-1, -1):
		return
	var target: Vector2 = MazeData.tile_to_pixel(chase_segment_target.x, chase_segment_target.y)
	if position.distance_to(target) <= ARRIVAL_TOLERANCE:
		position = target

func _can_see_player() -> bool:
	if global_position.distance_to(player.global_position) > 192.0:
		return false
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(global_position, player.global_position, 1)
	query.exclude = [self, player]
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	return hit.is_empty()

func _current_tile() -> Vector2i:
	return Vector2i(floori(position.x / MazeData.TILE_SIZE), floori(position.y / MazeData.TILE_SIZE))

func _current_player_tile() -> Vector2i:
	return Vector2i(floori(player.position.x / MazeData.TILE_SIZE), floori(player.position.y / MazeData.TILE_SIZE))

func _at_tile_center() -> bool:
	var center: Vector2 = MazeData.tile_to_pixel(_current_tile().x, _current_tile().y)
	return position.distance_to(center) <= ARRIVAL_TOLERANCE

func _waypoint_tile(index: int) -> Vector2i:
	return Vector2i(floori(waypoints[index].x / MazeData.TILE_SIZE), floori(waypoints[index].y / MazeData.TILE_SIZE))

func _next_path_step(start: Vector2i, finish: Vector2i) -> Vector2i:
	if start == finish:
		return Vector2i(-1, -1)
	var rows: Array[String] = MazeData.rows_for(level_number)
	var queue: Array[Vector2i] = [start]
	var previous: Dictionary = {start: Vector2i(-1, -1)}
	var directions: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
	while not queue.is_empty():
		var current: Vector2i = queue.pop_front()
		if current == finish:
			break
		for direction: Vector2i in directions:
			var next: Vector2i = current + direction
			if MazeData.is_walkable(rows, next) and not previous.has(next):
				previous[next] = current
				queue.append(next)
	if not previous.has(finish):
		return Vector2i(-1, -1)
	var step: Vector2i = finish
	while previous[step] != start and previous[step] != Vector2i(-1, -1):
		step = previous[step]
	return step

func _on_catch_zone_body_entered(body: Node2D) -> void:
	if body is Player:
		caught_player.emit()

func _make_solid_texture() -> ImageTexture:
	var image: Image = Image.create(1, 1, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	return ImageTexture.create_from_image(image)
