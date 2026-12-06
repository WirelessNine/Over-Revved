extends CharacterBody2D

const STEER_SPEED: float = 400.0
const STEER_TURN_FORCE: float = 8.0
const STEER_RETURN_FORCE: float = 12.0

const WHEEL_TURN_SPEED: float = 15.0
const BODY_TURN_SPEED: float = 5.0

const WHEEL_MAX_ANGLE: float = 32.0
const BODY_MAX_ANGLE: float = 22.0

var steer_direction: float = 0.0

@onready var body: Sprite2D = %Body
@onready var left_wheel: Sprite2D = %LeftWheel
@onready var right_wheel: Sprite2D = %RightWheel


func _physics_process(delta: float) -> void:
	steer_direction = Input.get_axis(&"left", &"right")

	var force: float = STEER_TURN_FORCE if not steer_direction == 0.0 else STEER_RETURN_FORCE
	var move_weight: float = 1.0 - exp(-force * delta)

	var target_velocity_x: float = steer_direction * STEER_SPEED
	velocity.x = lerpf(velocity.x, target_velocity_x, move_weight)

	move_and_slide()

	var target_wheel_rotation: float = steer_direction * deg_to_rad(WHEEL_MAX_ANGLE)
	var target_body_rotation: float = steer_direction * deg_to_rad(BODY_MAX_ANGLE)

	var wheel_weight: float = 1.0 - exp(-WHEEL_TURN_SPEED * delta)
	var body_weight: float = 1.0 - exp(-BODY_TURN_SPEED * delta)

	left_wheel.rotation = lerp_angle(left_wheel.rotation, target_wheel_rotation, wheel_weight)
	right_wheel.rotation = lerp_angle(right_wheel.rotation, target_wheel_rotation, wheel_weight)
	body.rotation = lerp_angle(body.rotation, target_body_rotation, body_weight)
