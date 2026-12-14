extends CanvasLayer

const PLATFORMING_LEVEL_PATH := "res://scenes/levels/platforming_level.tscn"
const TRAINING_LEVEL_PATH := "res://scenes/main.tscn"

@export var in_platforming := false

@onready var resume_button: Button = $CenterContainer/VBoxContainer/ResumeButton
@onready var level_button: Button = $CenterContainer/VBoxContainer/PlatformingButton


func _ready() -> void:
	if in_platforming:
		level_button.text = "Training"


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		_set_paused(not get_tree().paused)


func _set_paused(paused: bool) -> void:
	get_tree().paused = paused
	visible = paused
	if paused:
		resume_button.grab_focus()


func _on_resume_button_pressed() -> void:
	_set_paused(false)


func _on_exit_button_pressed() -> void:
	get_tree().quit()


func _on_platforming_button_pressed() -> void:
	var destination := TRAINING_LEVEL_PATH if in_platforming else PLATFORMING_LEVEL_PATH
	var tree := get_tree()
	var error := tree.change_scene_to_file(destination)
	if error != OK:
		push_error("Could not open %s (%s)." % [destination, error_string(error)])
		return
	tree.paused = false
