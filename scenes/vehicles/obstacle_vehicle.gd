class_name ObstacleVehicle
extends Area2D

const SPEED: float = -600.0

@export var variants: Array[AtlasTexture]
@export var sprite: Sprite2D
@export var particles: GPUParticles2D

var is_dead: bool = false


func process_movement(delta: float, player_speed: float) -> void:
	if is_dead:
		position.y += player_speed * delta
	else:
		position.y += (SPEED + player_speed) * delta


func explode() -> void:
	if is_dead:
		return

	is_dead = true

	var tween: Tween = create_tween()

	tween.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tween.set_parallel(true)

	tween.tween_property(sprite, ^"scale", Vector2.ZERO, 0.2)
	tween.tween_property(sprite, ^"modulate:a", 0.0, 0.2)

	particles.emitting = true

	#await particles.finished
#
#queue_free()


func randomize_stats() -> void:
	sprite.texture = variants.pick_random()
