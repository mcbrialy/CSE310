# Persists campaign selection, transition ownership, and physical key latches.
# This script is an autoload and has no scene-node attachment.
extends Node

enum AttemptState { LOADING, ACTIVE, RESULT, TRANSITION_PENDING }

var current_level: int = 1
var selected_level: int = 1
var staged_level: int = 0
var transition_guard: bool = false
var attempt_state: AttemptState = AttemptState.LOADING
var c_is_down: bool = false
var r_is_down: bool = false
var preflight_complete: bool = false

func begin_load() -> void:
	attempt_state = AttemptState.LOADING

func commit_loaded_level(level_number: int) -> void:
	current_level = level_number
	selected_level = level_number
	staged_level = 0
	transition_guard = false
	attempt_state = AttemptState.ACTIVE

func stage_level(level_number: int) -> bool:
	if transition_guard:
		return false
	transition_guard = true
	staged_level = level_number
	selected_level = level_number
	attempt_state = AttemptState.TRANSITION_PENDING
	return true

func target_level() -> int:
	return staged_level if staged_level > 0 else current_level

func reset_latches() -> void:
	c_is_down = false
	r_is_down = false
