class_name Player2D
extends CharacterBody2D

const STEER_SPEED: float = 400.0
const STEER_TURN_FORCE: float = 8.0
const STEER_RETURN_FORCE: float = 12.0

const MIN_STEER_SPEED: float = 400.0
const REDUCED_STEERING_RATE: float = 1.5

const ACCEL_MAX_SPEED: float = 1200.0
const ACCEL_SLOWED_MAX_SPEED: float = 450.0
const ACCEL_NITRO_MAX_SPEED: float = 1800.0
const ACCEL_RATE: float = 300.0
const ACCEL_NITRO_RATE: float = 600.0
const DEACCEL_RATE: float = 0.8

const WHEEL_TURN_SPEED: float = 15.0
const BODY_TURN_SPEED: float = 5.0

const WHEEL_MAX_ANGLE: float = 32.0
const BODY_MAX_ANGLE: float = 22.0

var steer_direction: float = 0.0
var steer_force: float = 0.0
var speed: float

var can_drive: bool = false
var is_slowed_down: bool = false
var is_immune: bool = false
var is_nitro_active: bool = false
var is_dead: bool = false

@onready var body: Sprite2D = %Body
@onready var left_wheel: Sprite2D = %LeftWheel
@onready var right_wheel: Sprite2D = %RightWheel
@onready var explosion_particles: GPUParticles2D = %Explosion
@onready var nitro_particles: GPUParticles2D = %Nitro
@onready var animation: AnimationPlayer = %Animation
@onready var explosion_sfx: AudioStreamPlayer = %ExplosionSFX
@onready var nitro_sfx: AudioStreamPlayer = %NitroSFX
@onready var drive_sfx: AudioStreamPlayer = %DriveSFX


func _physics_process(delta: float) -> void:
	_handle_acceleration(delta)
	_handle_steering(delta)
	_handle_visuals(delta)
	_handle_audio()

	move_and_slide()


func reset() -> void:
	speed = 0.0
	steer_direction = 0.0
	steer_force = 0.0

	velocity = Vector2.ZERO


func damage() -> void:
	if is_immune or is_nitro_active:
		return

	is_slowed_down = true
	is_immune = true

	animation.play(&"immunity")
	await get_tree().create_timer(1.0).timeout

	is_slowed_down = false


func explode() -> void:
	if is_dead:
		return

	is_dead = true

	var tween: Tween = create_tween()

	tween.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tween.set_parallel(true)

	tween.tween_property(body, ^"scale", Vector2.ZERO, 0.2)
	tween.tween_property(body, ^"modulate:a", 0.0, 0.2)

	explosion_particles.emitting = true
	explosion_sfx.play()


func _handle_steering(delta: float) -> void:
	steer_direction = Input.get_axis(&"left", &"right")

	var steer_factor: float = 0.0

	if speed > 0.0:
		var speed_ratio: float = clampf(speed / MIN_STEER_SPEED, 0.0, 1.0)
		steer_factor = pow(speed_ratio, REDUCED_STEERING_RATE)

	steer_force = steer_factor * steer_direction

	var turn_force: float = STEER_TURN_FORCE if not steer_force == 0.0 else STEER_RETURN_FORCE
	var turn_weight: float = 1.0 - exp(-turn_force * delta)

	var target_velocity_x: float = steer_force * STEER_SPEED

	if not can_drive or is_dead:
		target_velocity_x = 0.0

	velocity.x = lerpf(velocity.x, target_velocity_x, turn_weight)


func _handle_acceleration(delta: float) -> void:
	var is_accelerating: bool = Input.is_action_pressed(&"forward")

	if not can_drive or is_dead:
		is_accelerating = false
	elif is_nitro_active:
		is_accelerating = true

	if is_accelerating:
		var accel_rate: float
		var max_speed: float

		if is_slowed_down:
			accel_rate = ACCEL_RATE
			max_speed = ACCEL_SLOWED_MAX_SPEED
		elif is_nitro_active:
			accel_rate = ACCEL_NITRO_RATE
			max_speed = ACCEL_NITRO_MAX_SPEED
		else:
			accel_rate = ACCEL_RATE
			max_speed = ACCEL_MAX_SPEED

		speed += accel_rate * delta
		speed = clampf(speed, 0.0, max_speed)
	else:
		speed *= exp(-DEACCEL_RATE * delta)
		if speed < 35.0:
			speed = 0.0


func _handle_visuals(delta: float) -> void:
	var target_wheel_rotation: float = steer_direction * deg_to_rad(WHEEL_MAX_ANGLE)
	var target_body_rotation: float = steer_force * deg_to_rad(BODY_MAX_ANGLE)

	var wheel_weight: float = 1.0 - exp(-WHEEL_TURN_SPEED * delta)
	var body_weight: float = 1.0 - exp(-BODY_TURN_SPEED * delta)

	left_wheel.rotation = lerp_angle(left_wheel.rotation, target_wheel_rotation, wheel_weight)
	right_wheel.rotation = lerp_angle(right_wheel.rotation, target_wheel_rotation, wheel_weight)
	body.rotation = lerp_angle(body.rotation, target_body_rotation, body_weight)

	nitro_particles.emitting = is_nitro_active


func _handle_audio() -> void:
	nitro_sfx.playing = is_nitro_active

	var clamped_speed: float = clampf(speed, 0.0, 600.0)
	drive_sfx.volume_db = remap(clamped_speed, 0.0, 600.0, -25.0, -4.0)


func _on_animation_animation_finished() -> void:
	is_immune = false


func _on_hit_box_area_entered(area: Area2D) -> void:
	if area.is_dead:
		return

	if not is_immune:
		area.explode()

		var camera: ShakeCamera2D = get_viewport().get_camera_2d()
		camera.shake_strength = 15.0

		if is_nitro_active:
			Globals.score += 10
			Globals.update_highscore()

	damage()
