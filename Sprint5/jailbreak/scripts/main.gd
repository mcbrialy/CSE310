# Owns campaign loading, playfield fitting, attempt timing, outcomes, and transitions.
# This script attaches to the Main Node2D; CampaignState persists across reloads.
extends Node2D

var game_over: bool = false
var is_restarting: bool = false
var elapsed_usec: int = 0
var last_tick_usec: int = 0
var timer_open: bool = false
var level_number: int = 1
var preflight_errors: Array[String] = []
const STATE_LOADING: int = 0
const STATE_ACTIVE: int = 1
const STATE_RESULT: int = 2
@onready var exit_door: ExitDoor = $ExitDoor
@onready var player: Player = $Player
@onready var guard: Guard = $Guard
@onready var background: Node2D = $Background
@onready var walls: Node2D = $Walls
@onready var ui: GameUI = $UI
@onready var campaign_state: Node = get_node("/root/CampaignState")

func _enter_tree() -> void:
	# Child nodes generate their maze during _ready(), so publish the target
	# level before their ready callbacks run.
	var state: Node = get_node("/root/CampaignState")
	var target: int = state.target_level()
	state.selected_level = target

func _ready() -> void:
	campaign_state.begin_load()
	if not campaign_state.preflight_complete:
		preflight_errors = MazeData.validate_catalog()
		campaign_state.preflight_complete = preflight_errors.is_empty()
		for error_text: String in preflight_errors:
			push_error(error_text)
	if not preflight_errors.is_empty():
		campaign_state.attempt_state = STATE_LOADING
		get_tree().paused = true
		set_process(false)
		set_physics_process(false)
		return
	level_number = campaign_state.target_level()
	campaign_state.selected_level = level_number
	background.configure(level_number)
	walls.configure(level_number)
	_set_playfield_transform()
	guard.configure(level_number)
	var definition: Dictionary = MazeData.get_level(level_number)
	var player_tile: Vector2i = definition["player"]
	var exit_tile: Vector2i = definition["exit"]
	# Maze coordinates are local to Main, which applies the playfield scale and offset.
	player.position = MazeData.tile_to_pixel(player_tile.x, player_tile.y)
	exit_door.position = MazeData.tile_to_pixel(exit_tile.x, exit_tile.y)
	ui.hide_result()
	guard.caught_player.connect(_on_guard_caught_player)
	exit_door.reached_exit.connect(_on_exit_reached)
	ui.restart_requested.connect(_on_restart_requested)
	ui.continue_requested.connect(_on_continue_requested)
	campaign_state.commit_loaded_level(level_number)
	game_over = false
	is_restarting = false
	elapsed_usec = 0
	last_tick_usec = Time.get_ticks_usec()
	timer_open = true

func _process(_delta: float) -> void:
	if campaign_state.attempt_state != STATE_ACTIVE or get_tree().paused or not timer_open:
		return
	var now_usec: int = Time.get_ticks_usec()
	elapsed_usec += now_usec - last_tick_usec
	last_tick_usec = now_usec

func _set_playfield_transform() -> void:
	var rows: Array[String] = MazeData.rows_for(level_number)
	var width: float = rows[0].length() * MazeData.TILE_SIZE
	var height: float = rows.size() * MazeData.TILE_SIZE
	var fit_scale: float = minf(1024.0 / width, 576.0 / height)
	scale = Vector2(fit_scale, fit_scale)
	position = Vector2((1024.0 - width * fit_scale) * 0.5, (576.0 - height * fit_scale) * 0.5)

func _on_guard_caught_player() -> void:
	_accept_outcome(false)

func _on_exit_reached() -> void:
	_accept_outcome(true)

func _accept_outcome(passed: bool) -> void:
	if campaign_state.attempt_state != STATE_ACTIVE or game_over:
		return
	_stop_timer()
	game_over = true
	campaign_state.attempt_state = STATE_RESULT
	if passed:
		var formatted_time: String = _format_time(elapsed_usec)
		if level_number == 10:
			ui.show_result("YOU WIN! Restart (R)\nTime: " + formatted_time)
		else:
			ui.show_result("Level %d Passed! Continue? (C)\nTime: %s" % [level_number, formatted_time])
	else:
		ui.show_result("YOU WERE CAUGHT")
	get_tree().paused = true

func _format_time(microseconds: int) -> String:
	var hundredths: int = microseconds / 10000
	var minutes: int = hundredths / 6000
	var seconds: int = (hundredths / 100) % 60
	var remainder: int = hundredths % 100
	return "%02d:%02d.%02d" % [minutes, seconds, remainder]

func _stop_timer() -> void:
	if not timer_open:
		return
	var now_usec: int = Time.get_ticks_usec()
	elapsed_usec += now_usec - last_tick_usec
	last_tick_usec = now_usec
	timer_open = false

func _on_restart_requested() -> void:
	if campaign_state.transition_guard:
		return
	if campaign_state.attempt_state != STATE_ACTIVE and campaign_state.attempt_state != STATE_RESULT:
		return
	_stop_timer()
	if campaign_state.stage_level(campaign_state.current_level):
		get_tree().paused = false
		get_tree().reload_current_scene()

func _on_continue_requested() -> void:
	if campaign_state.transition_guard or campaign_state.attempt_state != STATE_RESULT or not game_over:
		return
	if level_number >= 10:
		return
	_stop_timer()
	if campaign_state.stage_level(level_number + 1):
		get_tree().paused = false
		get_tree().reload_current_scene()
