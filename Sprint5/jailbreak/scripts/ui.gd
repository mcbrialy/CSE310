# Owns campaign result text and pause-aware physical-key input on the UI CanvasLayer.
# It keeps C/R latches in CampaignState so scene reloads cannot create repeats.
extends CanvasLayer
class_name GameUI

signal restart_requested
signal continue_requested
@onready var message_label: Label = $MessageLabel
@onready var restart_button: Button = $RestartButton
@onready var campaign_state: Node = get_node("/root/CampaignState")

func _ready() -> void:
	restart_button.pressed.connect(_on_restart_button_pressed)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		campaign_state.reset_latches()

func _input(event: InputEvent) -> void:
	if not get_viewport().gui_get_focus_owner() and event is InputEventKey:
		_process_physical_key(event as InputEventKey)
	elif event is InputEventKey:
		_process_physical_key(event as InputEventKey)

func _process_physical_key(key_event: InputEventKey) -> void:
	if not get_window().has_focus():
		return
	if key_event.echo:
		return
	var is_press: bool = key_event.pressed
	if key_event.physical_keycode == KEY_C:
		if not is_press:
			campaign_state.c_is_down = false
		elif not campaign_state.c_is_down:
			campaign_state.c_is_down = true
			get_viewport().set_input_as_handled()
			continue_requested.emit()
	elif key_event.physical_keycode == KEY_R:
		if not is_press:
			campaign_state.r_is_down = false
		elif not campaign_state.r_is_down:
			campaign_state.r_is_down = true
			get_viewport().set_input_as_handled()
			restart_requested.emit()

func show_result(text: String) -> void:
	message_label.text = text
	message_label.show()
	restart_button.show()

func hide_result() -> void:
	message_label.hide()
	restart_button.hide()

func show_message(text: String) -> void:
	show_result(text)

func _on_restart_button_pressed() -> void:
	restart_requested.emit()
