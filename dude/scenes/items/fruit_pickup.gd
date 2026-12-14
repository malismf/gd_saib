extends Area2D

const FRUIT_TEXTURES: Array[Texture2D] = [
	preload("res://assets/items/cherries.png"),
	preload("res://assets/items/kiwi.png"),
	preload("res://assets/items/Melon.png"),
]


func _ready() -> void:
	$Sprite2D.texture = FRUIT_TEXTURES.pick_random()
