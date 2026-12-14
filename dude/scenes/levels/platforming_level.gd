extends Node2D

const WoodenPlatform := preload("res://scenes/items/wooden_platform.gd")
const WOODEN_PLATFORM_SCENE := preload("res://scenes/items/wooden_platform.tscn")

@export_range(96.0, 20000.0, 1.0, "or_greater") var level_length: float = 3040.0
@export_range(0.0, 256.0, 1.0, "or_greater") var gap: float = 32.0

@onready var platforms: Node2D = $Platforms
@onready var camera: Camera2D = $PhysicsDude/Camera2D


func _ready() -> void:
	_generate_platforms()

	var viewport_size := get_viewport_rect().size
	camera.limit_left = 0
	camera.limit_right = ceili(maxf(level_length, viewport_size.x))
	camera.limit_top = 0
	camera.limit_bottom = ceili(viewport_size.y)
	camera.enabled = true


func _generate_platforms() -> void:
	var left_edge := 0.0
	var phase := 0.0

	while true:
		var platform := WOODEN_PLATFORM_SCENE.instantiate() as WoodenPlatform
		var width := platform.get_width()
		if left_edge + width > level_length:
			platform.free()
			return

		platform.position.x = left_edge + width * 0.5
		platform.phase_offset = phase
		platforms.add_child(platform, true)
		left_edge += width + gap
		phase += 0.65
