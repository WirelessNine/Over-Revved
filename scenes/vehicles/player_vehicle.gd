extends CharacterBody2D

const STEER_SPEED: float = 250.0
const STEER_ACCELERATION: float = 8.0

var steer_direction: float = 0.0


func _physics_process(delta: float) -> void:
	steer_direction = Input.get_axis(&"left", &"right")

	var steer_weight: float = delta * STEER_ACCELERATION

	velocity.x = lerpf(velocity.x, STEER_SPEED * steer_direction, steer_weight)

	move_and_slide()
