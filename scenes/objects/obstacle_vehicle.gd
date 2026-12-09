class_name ObstacleVehicle
extends Area2D

const SPEED: float = -600.0

@export var variants: Array[AtlasTexture]
@export var sprite: Sprite2D


func randomize_stats() -> void:
	sprite.texture = variants.pick_random()
