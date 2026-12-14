extends Node2D

const WoodenPlatform := preload("res://scenes/items/wooden_platform.gd")
const WOODEN_PLATFORM_SCENE := preload("res://scenes/items/wooden_platform.tscn")
const FRUIT_SCENE := preload("res://scenes/items/fruit_pickup.tscn")
const MAX_HEALTH := 3
const FALL_MARGIN := 64.0
const LOST_HEART_MODULATE := Color(0.6, 0.6, 0.6, 0.35)

@export_range(96.0, 20000.0, 1.0, "or_greater") var level_length: float = 3040.0
@export_range(0.0, 256.0, 1.0, "or_greater") var gap: float = 32.0

var _health := MAX_HEALTH
var _restart_pending := false

@onready var platforms: Node2D = $Platforms
@onready var player: CharacterBody2D = $PhysicsDude
@onready var camera: Camera2D = $PhysicsDude/Camera2D
@onready var hearts: HBoxContainer = $HealthHUD/Panel/Hearts
@onready var _spawn_position: Vector2 = player.position


func _ready() -> void:
	var last_platform := _generate_platforms()
	if last_platform != null:
		var fruit := FRUIT_SCENE.instantiate() as Area2D
		fruit.position.y = -28.0
		fruit.body_entered.connect(_on_fruit_body_entered)
		last_platform.add_child(fruit)

	var viewport_size := get_viewport_rect().size
	camera.limit_left = 0
	camera.limit_right = ceili(maxf(level_length, viewport_size.x))
	camera.limit_top = 0
	camera.limit_bottom = ceili(viewport_size.y)
	camera.enabled = true
	_update_hearts()


func _physics_process(_delta: float) -> void:
	var fall_y := maxf(camera.limit_bottom, platforms.position.y) + FALL_MARGIN
	if _restart_pending or player.position.y <= fall_y:
		return

	_health -= 1
	_update_hearts()
	if _health == 0:
		_queue_restart()
		return

	_respawn_player()


func _respawn_player() -> void:
	player.position = _spawn_position
	player.velocity = Vector2.ZERO
	player.reset_physics_interpolation()


func _update_hearts() -> void:
	for index in hearts.get_child_count():
		var heart := hearts.get_child(index) as TextureRect
		heart.modulate = Color.WHITE if index < _health else LOST_HEART_MODULATE


func _generate_platforms() -> WoodenPlatform:
	var left_edge := 0.0
	var phase := 0.0
	var last_platform: WoodenPlatform

	while true:
		var platform := WOODEN_PLATFORM_SCENE.instantiate() as WoodenPlatform
		var width := platform.get_width()
		if left_edge + width > level_length:
			platform.free()
			break

		platform.position.x = left_edge + width * 0.5
		platform.phase_offset = phase
		platforms.add_child(platform, true)
		last_platform = platform
		left_edge += width + gap
		phase += 0.65

	return last_platform


func _on_fruit_body_entered(body: Node2D) -> void:
	if body == player:
		_queue_restart()


func _queue_restart() -> void:
	if _restart_pending:
		return
	_restart_pending = true
	_restart_level.call_deferred()


func _restart_level() -> void:
	var tree := get_tree()
	if tree == null or tree.current_scene != self:
		return

	var error := tree.reload_current_scene()
	if error != OK:
		_restart_pending = false
		if _health == 0:
			_health = MAX_HEALTH
			_update_hearts()
			_respawn_player()
		push_error("Could not restart the platforming level (%s)." % error_string(error))
		return
	tree.paused = false
