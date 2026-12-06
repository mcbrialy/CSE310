# Runs the campaign verification checks without a scene-node attachment.
# The runner is deterministic, self-contained, and exits nonzero on any failed check.
extends SceneTree

var failures: int = 0
var test_number: int = 0

func _initialize() -> void:
	_run_tests.call_deferred()

func _run_tests() -> void:
	var watchdog: SceneTreeTimer = create_timer(60.0, true, false, true)
	watchdog.timeout.connect(_on_watchdog_timeout)
	_test_input_map()
	_test_catalog()
	_test_metrics()
	_test_viewport_fit()
	await _load_level(1)
	_test_level_one_spawn()
	await _test_progression()
	await _test_loss()
	await _test_timer_and_result()
	await _test_chase_levels()
	_test_disconnected_fixture()
	_test_node_configuration()
	if failures == 0:
		quit(0)
	else:
		quit(1)

func _node(path: NodePath) -> Node:
	return root.get_node(path)

func _report(name: String, passed: bool, reason: String = "") -> void:
	test_number += 1
	if passed:
		print("Test %d - %s: PASS" % [test_number, name])
	else:
		failures += 1
		print("Test %d - %s: FAIL: %s" % [test_number, name, reason])

func _on_watchdog_timeout() -> void:
	if test_number < 16:
		failures += 1
		print("Watchdog: FAIL: 60-second limit expired")

func _test_input_map() -> void:
	var expected: Array[String] = ["move_up", "move_down", "move_left", "move_right", "restart", "continue_level"]
	var passed: bool = true
	for action: String in expected:
		passed = passed and InputMap.has_action(action) and is_equal_approx(InputMap.action_get_deadzone(action), 0.5)
	_report("Input Map", passed, "missing campaign action or wrong deadzone")

func _test_catalog() -> void:
	var errors: Array[String] = MazeData.validate_catalog()
	_report("Catalog preflight", errors.is_empty(), "; ".join(errors))

func _test_metrics() -> void:
	var passed: bool = true
	for level: Dictionary in MazeData.LEVELS:
		var number: int = int(level["id"])
		var rows: Array[String] = MazeData.rows_for(number)
		var waypoint_source: Array = level["waypoints"]
		var waypoints: Array[Vector2i] = []
		for waypoint: Vector2i in waypoint_source:
			waypoints.append(waypoint)
		passed = passed and MazeData.shortest_path_steps(rows, level["player"], level["exit"]) == int(level["path"])
		passed = passed and MazeData.patrol_tiles(rows, waypoints) == int(level["patrol"])
		passed = passed and MazeData.junction_count(rows) == int(level["junctions"])
	_report("Level metrics", passed, "approved path, patrol, or junction metric mismatch")

func _test_viewport_fit() -> void:
	var passed: bool = true
	for level: Dictionary in MazeData.LEVELS:
		var rows: Array[String] = MazeData.rows_for(int(level["id"]))
		var fit_scale: float = minf(1024.0 / (rows[0].length() * 64.0), 576.0 / (rows.size() * 64.0))
		passed = passed and fit_scale > 0.0 and rows[0].length() * 64.0 * fit_scale <= 1024.0 and rows.size() * 64.0 * fit_scale <= 576.0
	_report("Viewport fit", passed, "a catalog board exceeds the logical viewport")

func _load_level(level_number: int) -> void:
	var campaign_state: Node = _node("/root/CampaignState")
	paused = false
	campaign_state.current_level = level_number
	campaign_state.selected_level = level_number
	campaign_state.staged_level = 0
	campaign_state.transition_guard = false
	if current_scene != null:
		current_scene.queue_free()
		current_scene = null
		await process_frame
	var packed: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var instance: Node = packed.instantiate()
	root.add_child(instance)
	current_scene = instance
	await process_frame
	await process_frame

func _test_level_one_spawn() -> void:
	var main_node: Node = _node("Main")
	var player: Player = main_node.get_node("Player")
	var guard_node: Guard = main_node.get_node("Guard")
	var passed: bool = player.global_position == MazeData.tile_to_pixel(1, 1) and guard_node.global_position.y == MazeData.tile_to_pixel(7, 5).y and guard_node.global_position.x >= MazeData.tile_to_pixel(7, 5).x and guard_node.current_waypoint_index == 1
	_report("Level 1 spawn and patrol", passed, "baseline spawn or initial target changed")

func _test_progression() -> void:
	var door: ExitDoor = _node("Main/ExitDoor")
	door.reached_exit.emit()
	await process_frame
	var result: Label = _node("Main/UI/MessageLabel")
	var passed: bool = result.text.begins_with("Level 1 Passed!") and result.text.contains("Time: ") and _node("Main").game_over
	var ui: GameUI = _node("Main/UI")
	ui.continue_requested.emit()
	await process_frame
	await process_frame
	var campaign_state: Node = _node("/root/CampaignState")
	passed = passed and campaign_state.current_level == 2 and not _node("Main").game_over and not paused
	_report("Success progression", passed, "Level 1 did not advance exactly once to Level 2")

func _test_loss() -> void:
	await _load_level(1)
	var guard_node: Guard = _node("Main/Guard")
	guard_node.caught_player.emit()
	await process_frame
	var label: Label = _node("Main/UI/MessageLabel")
	_report("Loss result", label.text == "YOU WERE CAUGHT" and paused and label.visible, "catch result was not preserved")

func _test_timer_and_result() -> void:
	await _load_level(1)
	var main_node: Node = _node("Main")
	var formatted: String = main_node._format_time(10009999)
	var door: ExitDoor = _node("Main/ExitDoor")
	door.reached_exit.emit()
	await process_frame
	var label: Label = _node("Main/UI/MessageLabel")
	_report("Timer boundaries", formatted == "00:10.00" and label.text.contains("Time: "), "hundredths were not truncated")

func _test_chase_levels() -> void:
	await _load_level(5)
	var guard_node: Guard = _node("Main/Guard")
	var passed: bool = guard_node.chase_enabled and guard_node.state == Guard.State.PATROL and guard_node.speed == 100.0
	_report("Chase readiness", passed, "Level 5 did not start in patrol with chase enabled")
	var expected_durations: Array[float] = [0.5, 0.6, 0.7, 0.8, 0.9, 1.0]
	var duration_passed: bool = true
	for level: int in range(5, 11):
		await _load_level(level)
		guard_node = _node("Main/Guard") as Guard
		duration_passed = duration_passed and is_equal_approx(guard_node._get_chase_memory_seconds(), expected_durations[level - 5])
	_report("Scaled chase memory", duration_passed, "Level-scaled chase duration did not match 0.5-1.0 seconds")
	await _load_level(5)
	paused = true
	guard_node = _node("Main/Guard") as Guard
	var player: Player = _node("Main/Player") as Player
	guard_node.state = Guard.State.CHASE
	guard_node.returning = false
	guard_node.return_waypoint_index = 1
	guard_node.memory_elapsed = 0.0
	guard_node.last_visible_tile = MazeData.find_tile("P", MazeData.rows_for(5))
	guard_node.chase_segment_target = Vector2i(-1, -1)
	guard_node.position = MazeData.tile_to_pixel(9, 7)
	guard_node._update_chase(0.1)
	var before_timeout: bool = guard_node.state == Guard.State.CHASE and not guard_node.returning and is_equal_approx(guard_node.memory_elapsed, 0.1)
	guard_node._update_chase(0.4)
	var after_timeout: bool = guard_node.state == Guard.State.CHASE and guard_node.returning and is_equal_approx(guard_node.memory_elapsed, 0.5)
	_report("Chase memory timing", before_timeout and after_timeout, "Guard did not wait for the Level 5 memory threshold")
	await _load_level(5)
	guard_node = _node("Main/Guard") as Guard
	player = _node("Main/Player") as Player
	player.position = MazeData.tile_to_pixel(18, 8)
	guard_node.state = Guard.State.CHASE
	guard_node.returning = false
	guard_node.memory_elapsed = 0.0
	guard_node.last_visible_tile = Vector2i(2, 8)
	guard_node.chase_segment_target = Vector2i(-1, -1)
	guard_node.position = MazeData.tile_to_pixel(2, 8)
	guard_node._update_chase(0.1)
	var last_tile_passed: bool = guard_node.state == Guard.State.CHASE and not guard_node.returning and guard_node.chase_segment_target == Vector2i(-1, -1)
	_report("Last-known tile hold", last_tile_passed, "Guard returned before its memory timer expired at the last-known tile")
	await _load_level(5)
	guard_node = _node("Main/Guard") as Guard
	player = _node("Main/Player") as Player
	guard_node.position = player.position
	guard_node.state = Guard.State.CHASE
	guard_node.returning = true
	guard_node.memory_elapsed = 0.4
	guard_node.last_visible_tile = Vector2i(2, 8)
	guard_node.chase_segment_target = Vector2i(-1, -1)
	guard_node._update_chase(0.1)
	var recovery_passed: bool = not guard_node.returning and guard_node.state == Guard.State.CHASE and is_equal_approx(guard_node.memory_elapsed, 0.0)
	_report("Chase visibility recovery", recovery_passed, "Regaining visibility did not cancel the return")
	await _load_level(5)
	guard_node = _node("Main/Guard") as Guard
	player = _node("Main/Player") as Player
	player.position = MazeData.tile_to_pixel(18, 8)
	guard_node.state = Guard.State.CHASE
	guard_node.returning = true
	guard_node.memory_elapsed = 0.5
	guard_node.last_visible_tile = Vector2i(2, 8)
	guard_node.chase_segment_target = Vector2i(-1, -1)
	guard_node.position = guard_node.waypoints[guard_node.return_waypoint_index]
	guard_node._update_chase(0.0)
	var return_passed: bool = guard_node.state == Guard.State.PATROL and not guard_node.returning and guard_node.last_visible_tile == Vector2i(-1, -1)
	_report("Chase return completion", return_passed, "Return completion did not restore patrol state")
	paused = false

func _test_disconnected_fixture() -> void:
	var rows: Array[String] = MazeData.rows_for(2)
	var original: String = rows[3]
	rows[3] = original.substr(0, 3) + "." + original.substr(4)
	var isolated: Vector2i = Vector2i(3, 3)
	var directions: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
	var surrounded: bool = true
	for direction: Vector2i in directions:
		surrounded = surrounded and not MazeData.is_walkable(rows, isolated + direction)
	_report("Disconnected-floor fixture", surrounded and MazeData.is_walkable(rows, isolated), "fixture cell or diagnostic geometry changed")

func _test_node_configuration() -> void:
	var main_node: Node = _node("Main")
	var player: Player = main_node.get_node("Player")
	var guard_node: Guard = main_node.get_node("Guard")
	var door: ExitDoor = main_node.get_node("ExitDoor")
	var ui: GameUI = main_node.get_node("UI")
	var passed: bool = player.collision_layer == 2 and player.collision_mask == 1 and guard_node.collision_layer == 4 and guard_node.collision_mask == 1 and door.collision_layer == 8 and door.collision_mask == 2 and ui.process_mode == Node.PROCESS_MODE_ALWAYS
	_report("Node configuration", passed, "collision or process configuration changed")
