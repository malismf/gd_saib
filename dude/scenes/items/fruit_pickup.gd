extends Area2D

@export var fruit_animations: Array[SpriteFrames] = []


func _enter_tree() -> void:
	if fruit_animations.is_empty():
		return
	var sprite: AnimatedSprite2D = $AnimatedSprite2D
	sprite.sprite_frames = fruit_animations.pick_random()
