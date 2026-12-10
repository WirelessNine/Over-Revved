extends Node

const NITRO_MESSAGES: Array[String] = [
	"Ludicrous Speed!",
	"At the Speed of Light!",
	"Cranked to 11!",
	"Overcharged!",
	"Lightning-fast!",
]

var spawn_points: Array[float] = [-128.0, -64.0, 0.0, 64.0, 128.0]

var has_started: bool = false
var is_restarting: bool = false

var active_motion_nodes: Array[Node2D]
var vehicle_spawn_level: float = 1.0

var parallaxes: Array[Parallax2D]

var _nitro_charge_sfx_played: bool = false

@onready var parallax_root: Node2D = %ParallaxRoot

@onready var player: Player2D = %Player
@onready var camera: ShakeCamera2D = %Camera

@onready var ui_animation: AnimationPlayer = %UIAnimation
@onready var message_animator: AnimationPlayer = %MessageAnimator

@onready var message_label: Label = %Message

@onready var start_sfx: AudioStreamPlayer = %StartSFX
@onready var checkpoint_sfx: AudioStreamPlayer = %CheckpointSFX
@onready var explosion_sfx: AudioStreamPlayer = %ExplosionSFX
@onready var nitro_sfx: AudioStreamPlayer = %NitroSFX
@onready var nitro_charged_sfx: AudioStreamPlayer = %NitroChargedSFX


func _ready() -> void:
	set_physics_process(false)

	Transition.fade_out()

	for x: Node in parallax_root.get_children():
		if x is not Parallax2D:
			continue

		parallaxes.append(x)


func _physics_process(delta: float) -> void:
	process_environment(delta)
	process_data(delta)

	update_camera(delta)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"forward"):
		start_game()
	elif event.is_action_pressed(&"restart"):
		restart_game()

	if event.is_action_pressed(&"nitro") and Globals.nitro >= 100.0 and not player.is_nitro_active:
		show_message(NITRO_MESSAGES.pick_random(), Color(0.28, 0.94, 1.0, 1.0))
		player.is_nitro_active = true
		nitro_sfx.play()


func process_environment(delta: float) -> void:
	set_parallax_speed(player.speed)

	for x: int in range(active_motion_nodes.size() - 1, -1, -1):
		var node: Node2D = active_motion_nodes[x]

		if not node:
			active_motion_nodes.remove_at(x)
			continue

		if node is ObstacleVehicle:
			node.process_movement(delta, player.speed)

			if node.position.y < Globals.VEHICLE_TOP_DESPAWN_POINT:
				active_motion_nodes.remove_at(x)
				node.queue_free()
		else:
			node.position.y += player.speed * delta

		if node.position.y > Globals.VEHICLE_LOW_DESPAWN_POINT:
			active_motion_nodes.remove_at(x)
			node.queue_free()


func process_data(delta: float) -> void:
	Globals.add_distance_traveled(delta, player.speed)

	if not player.is_nitro_active:
		Globals.add_nitro(delta)

		if Globals.nitro >= 99.0 and not _nitro_charge_sfx_played:
			_nitro_charge_sfx_played = true
			nitro_charged_sfx.play()

	else:
		Globals.remove_nitro(delta)

		if Globals.nitro <= 0.0:
			player.is_nitro_active = false
			_nitro_charge_sfx_played = false

	Globals.remove_time(delta)

	if Globals.time_left <= 0.0:
		restart_game()

	if Globals.distance_traveled >= Globals.get_next_checkpoint_distance():
		show_message("Checkpoint Reached!", Color(0.837, 0.88, 0.361, 1.0))

		Globals.checkpoint += 1
		Globals.add_score()
		Globals.add_time()

		spawn_checkpoint_sprite()
		checkpoint_sfx.play()

	if Globals.distance_traveled >= get_next_vehicle_spawn_distance():
		vehicle_spawn_level += 1
		spawn_points.shuffle()

		for x: float in spawn_points.slice(0, randi_range(2, 3)):
			spawn_vehicle(x)


func start_game() -> void:
	if has_started:
		return

	has_started = true

	ui_animation.play(&"start")
	start_sfx.play()
	show_message("Go!", Color(0.499, 0.88, 0.361, 1.0))

	player.can_drive = true

	set_physics_process(true)
	spawn_checkpoint_sprite()


func restart_game() -> void:
	if is_restarting:
		return

	is_restarting = true
	player.can_drive = false
	player.explode()
	camera.shake_strength = 15.0

	Transition.fade_in()

	await Transition.transition_finished

	Globals.reset_data()
	get_tree().reload_current_scene()


func show_message(text: String, color: Color) -> void:
	message_animator.stop()

	message_label.text = text
	message_label.label_settings.font_color = color

	message_animator.play(&"show")


func set_parallax_speed(value: float) -> void:
	var increased_value: float = value * 1.5

	for x: Parallax2D in parallaxes:
		x.autoscroll.y = abs(increased_value)


func get_next_vehicle_spawn_distance() -> float:
	return Globals.VEHICLE_SPAWN_DISTANCE * vehicle_spawn_level


func update_camera(delta: float) -> void:
	var clamped_speed: float = clampf(player.speed, 500.0, 850.0)
	var target_zoom: float = remap(clamped_speed, 500.0, 850.0, 1.0, 0.8)
	var target_offset: float = remap(clamped_speed, 500.0, 850.0, 0.0, -68.0) - 100.0

	var nitro_clamped_speed: float = clampf(player.speed, 1300.0, 1800.0)
	var target_shake: float = remap(nitro_clamped_speed, 1300.0, 1800.0, 0.0, 4.0)

	if player.speed > 1300.0:
		target_zoom = 0.7

	var weight: float = 1.0 - exp(-6.0 * delta)
	camera.zoom = camera.zoom.lerp(Vector2.ONE * target_zoom, weight)
	camera.position.y = lerpf(camera.position.y, target_offset, weight)
	camera.constant_shake = target_shake


func spawn_vehicle(pos: float) -> void:
	var vehicle_scene: PackedScene = Globals.get_random_vehicle()
	var vehicle: ObstacleVehicle = vehicle_scene.instantiate()

	vehicle.randomize_stats()
	vehicle.global_position.x = pos
	vehicle.global_position.y = -800.0 - randf_range(0.0, 500.0)

	vehicle.exploded.connect(explosion_sfx.play)

	active_motion_nodes.append(vehicle)
	add_child(vehicle)


func spawn_checkpoint_sprite() -> void:
	var sprite: Sprite2D = Globals.CHECKPOINT_SPRITE.instantiate()

	sprite.position.x = 0.0
	sprite.position.y = -(Globals.get_next_checkpoint_distance() - Globals.distance_traveled) * 4.0

	add_child(sprite)
	active_motion_nodes.append(sprite)
