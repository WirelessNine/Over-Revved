class_name ObstacleVehicle
extends Area2D

@export var variants: Array[AtlasTexture]
@export var sprite: Sprite2D
@export var min_speed: float = 200.0
@export var max_speed: float = 400.0

var speed: float = 0.0


func randomize_stats() -> void:
	speed = -randf_range(min_speed, max_speed)
	sprite.texture = variants.pick_random()
