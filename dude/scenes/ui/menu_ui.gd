extends CanvasLayer

const PLATFORMING_LEVEL_PATH := "res://scenes/levels/platforming_level.tscn"

@onready var resume_button: Button = $CenterContainer/VBoxContainer/ResumeButton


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
	var tree := get_tree()
	var error := tree.change_scene_to_file(PLATFORMING_LEVEL_PATH)
	if error != OK:
		push_error("Could not open the platforming level (%s)." % error_string(error))
		return
	tree.paused = false
