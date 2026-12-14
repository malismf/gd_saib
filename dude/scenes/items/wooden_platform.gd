extends AnimatableBody2D

@export_range(0.0, 128.0, 1.0, "or_greater") var vertical_amplitude: float = 24.0
@export_range(0.1, 15.0, 0.1, "or_greater") var cycle_duration: float = 3.2

var phase_offset: float = 0.0
var _elapsed: float = 0.0

@onready var _center_y: float = position.y


func _ready() -> void:
	position.y = _center_y + sin(phase_offset) * vertical_amplitude


func _physics_process(delta: float) -> void:
	_elapsed = fposmod(_elapsed + delta, cycle_duration)
	var phase := phase_offset + TAU * _elapsed / cycle_duration
	position.y = _center_y + sin(phase) * vertical_amplitude


func get_width() -> float:
	var rectangle := $CollisionShape2D.shape as RectangleShape2D
	return rectangle.size.x
