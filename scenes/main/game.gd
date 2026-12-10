extends Node

const CHECKPOINT_SPRITE: PackedScene = preload("uid://hrux0g334udu")

const CHECKPOINT_DISTANCE: float = 2000.0
const CHECKPOINT_EXPONENT: float = 1.2

const SCORE_PER_CHECKPOINT: int = 100
const TIME_PER_CHECKPOINT: float = 10.0

const NITRO_LOAD: float = 5.0
const NITRO_USAGE: float = 15.0

const VEHICLE_SPAWN_DISTANCE: float = 300.0
const VEHICLE_LOW_DESPAWN_POINT: float = 650.0
const VEHICLE_TOP_DESPAWN_POINT: float = -2000.0

const VEHICLES: Array[PackedScene] = [
	preload("uid://b0atxbyl1uy8g"),
	preload("uid://cysunmemdc62f"),
	preload("uid://bjfjqx1niym3l"),
	preload("uid://cqndgcgxptcvu"),
]

var active_vehicles: Array[ObstacleVehicle]
var active_checkpoints: Array[Sprite2D]
var spawn_points: Array[float] = [-128.0, -64.0, 0.0, 64.0, 128.0]

var score: int = 0
var highscore: int = 0
var checkpoint: float = 1.0
var distance_traveled: float = 0.0
var vehicle_spawn_level: float = 1.0
var nitro: float = 0.0

var time_left: float = 20.0

var game_started: bool = false

@onready var road_parallax: Parallax2D = %Road
@onready var grass_parallax: Parallax2D = %Grass
@onready var fence_parallax: Parallax2D = %Fence
@onready var trees_parallax: Parallax2D = %Trees
@onready var sidewalk_parallax: Parallax2D = %Sidewalk

@onready var player_vehicle: Player2D = %PlayerVehicle
@onready var camera: Camera2D = %Camera

@onready var ui_layer: CanvasLayer = %UILayer
@onready var ui_animation: AnimationPlayer = %UIAnimation

@onready var highscore_label: Label = %Highscore


func _ready() -> void:
	reset_game()


func _physics_process(delta: float) -> void:
	_vehicle_process(delta)
	_motion_process(delta)

	update_camera(delta)
	ui_layer.update(
		player_vehicle.speed if not player_vehicle.is_nitro_active else (player_vehicle.speed * 2.0),
		distance_traveled,
		score,
		checkpoint,
		get_next_checkpoint_progress(),
		time_left,
		nitro,
	)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"forward"):
		start_game()
	elif event.is_action_pressed(&"restart"):
		restart_game()

	if event.is_action_pressed(&"nitro") and nitro >= 100.0:
		player_vehicle.is_nitro_active = true


func start_game() -> void:
	if game_started:
		return

	game_started = true
	ui_animation.play(&"start")

	player_vehicle.can_drive = true

	spawn_checkpoint_sprite()


func restart_game() -> void:
	if not game_started:
		return

	game_started = false
	player_vehicle.can_drive = false

	Transition.fade_in()

	await Transition.transition_finished

	highscore_label.text = "HIGHSCORE: %d" % highscore

	reset_game()

	Transition.fade_out()


func reset_game() -> void:
	ui_animation.play(&"RESET")
	player_vehicle.reset()
	player_vehicle.position.x = 0.0

	time_left = 15.0
	score = 0
	distance_traveled = 0
	checkpoint = 1.0
	vehicle_spawn_level = 1.0

	for x: ObstacleVehicle in active_vehicles:
		x.queue_free()

	for x: Sprite2D in active_checkpoints:
		x.queue_free()

	active_vehicles.clear()
	active_checkpoints.clear()


func set_highscore(value: int) -> void:
	highscore = maxi(value, highscore)


func set_parallax_speed(value: float) -> void:
	var increased_value: float = value * 1.5

	road_parallax.autoscroll.y = abs(increased_value)
	grass_parallax.autoscroll.y = abs(increased_value)
	fence_parallax.autoscroll.y = abs(increased_value)
	trees_parallax.autoscroll.y = abs(increased_value)
	sidewalk_parallax.autoscroll.y = abs(increased_value)


func get_next_vehicle_spawn_distance() -> float:
	return VEHICLE_SPAWN_DISTANCE * vehicle_spawn_level


func get_next_checkpoint_distance() -> float:
	return CHECKPOINT_DISTANCE * pow(checkpoint, CHECKPOINT_EXPONENT)


func get_next_checkpoint_progress() -> float:
	var previous_distance: float = 0.0

	if checkpoint > 1.0:
		previous_distance = CHECKPOINT_DISTANCE * pow(checkpoint - 1, CHECKPOINT_EXPONENT)

	var next_distance: float = get_next_checkpoint_distance()
	var distance: float = next_distance - previous_distance

	if distance <= 0.0:
		distance = 0.1

	return clampf((distance_traveled - previous_distance) / distance, 0.0, 1.0)


func update_camera(delta: float) -> void:
	var clamped_speed: float = clampf(player_vehicle.speed, 500.0, 850.0)
	var target_zoom: float = remap(clamped_speed, 500.0, 850.0, 1.0, 0.8)
	var target_offset: float = remap(clamped_speed, 500.0, 850.0, 0.0, -68.0)

	var weight: float = 1.0 - exp(-6.0 * delta)
	camera.zoom = camera.zoom.lerp(Vector2.ONE * target_zoom, weight)
	camera.offset.y = lerpf(camera.offset.y, target_offset, weight)


func spawn_vehicle(pos: float) -> void:
	var vehicle_scene: PackedScene = get_random_vehicle()
	var vehicle: ObstacleVehicle = vehicle_scene.instantiate()

	vehicle.randomize_stats()
	vehicle.global_position.x = pos
	vehicle.global_position.y = -800.0 - randf_range(0.0, 500.0)

	active_vehicles.append(vehicle)
	add_child(vehicle)


func spawn_checkpoint_sprite() -> void:
	var sprite: Sprite2D = CHECKPOINT_SPRITE.instantiate()

	sprite.position.x = 0.0
	sprite.position.y = -(get_next_checkpoint_distance() - distance_traveled) * 4.0

	add_child(sprite)
	active_checkpoints.append(sprite)


func get_random_vehicle() -> PackedScene:
	var random: float = randf()

	if random >= 0.60:
		return VEHICLES[0]
	elif random >= 0.30:
		return VEHICLES[1]
	elif random >= 0.04:
		return VEHICLES[2]
	else:
		return VEHICLES[3]


func _vehicle_process(delta: float) -> void:
	for x: int in range(active_vehicles.size() - 1, -1, -1):
		var vehicle: ObstacleVehicle = active_vehicles[x]

		vehicle.position.y += (vehicle.SPEED + player_vehicle.speed) * delta

		if (
			vehicle.position.y > VEHICLE_LOW_DESPAWN_POINT
			or vehicle.position.y < VEHICLE_TOP_DESPAWN_POINT
		):
			active_vehicles.remove_at(x)
			vehicle.queue_free()

	for x: int in range(active_checkpoints.size() - 1, -1, -1):
		var sprite: Sprite2D = active_checkpoints[x]

		sprite.position.y += player_vehicle.speed * delta

		if sprite.position.y > VEHICLE_LOW_DESPAWN_POINT:
			active_checkpoints.remove_at(x)
			sprite.queue_free()


func _motion_process(delta: float) -> void:
	distance_traveled += (player_vehicle.speed / 4.0) * delta

	if not player_vehicle.is_nitro_active:
		nitro += NITRO_LOAD * delta
	else:
		nitro -= NITRO_USAGE * delta

		if nitro <= 0.0:
			player_vehicle.is_nitro_active = false

	nitro = clampf(nitro, 0.0, 100.0)

	set_parallax_speed(player_vehicle.speed)

	if game_started:
		time_left -= delta
		time_left = clampf(time_left, 0.0, 999.9)

		if time_left <= 0.0:
			restart_game()

	if distance_traveled >= get_next_checkpoint_distance():
		checkpoint += 1
		score += SCORE_PER_CHECKPOINT
		time_left += TIME_PER_CHECKPOINT
		spawn_checkpoint_sprite()
		set_highscore(score)

	if distance_traveled >= get_next_vehicle_spawn_distance():
		vehicle_spawn_level += 1

		spawn_points.shuffle()

		for x: float in spawn_points.slice(0, randi_range(2, 3)):
			spawn_vehicle(x)
