extends Node

const VEHICLE_DESPAWN_POINT: float = 650.0
const VEHICLES: Array[PackedScene] = [
	preload("uid://b0atxbyl1uy8g"),
	preload("uid://cysunmemdc62f"),
	preload("uid://bjfjqx1niym3l"),
	preload("uid://cqndgcgxptcvu"),
]

var active_vehicles: Array[ObstacleVehicle]
var spawn_points: Array[float] = [-128.0, -64.0, 0.0, 64.0, 128.0]

var distance_traveled: float = 0.0

@onready var road_parallax: Parallax2D = %Road
@onready var grass_parallax: Parallax2D = %Grass
@onready var fence_parallax: Parallax2D = %Fence
@onready var trees_parallax: Parallax2D = %Trees
@onready var sidewalk_parallax: Parallax2D = %Sidewalk

@onready var player_vehicle: Player2D = %PlayerVehicle
@onready var camera: Camera2D = %Camera

@onready var ui_layer: CanvasLayer = %UILayer


func _ready() -> void:
	pass


func _physics_process(delta: float) -> void:
	_vehicle_process(delta)
	_motion_process(delta)

	update_camera(delta)
	ui_layer.update(player_vehicle.speed, distance_traveled, 0)


func set_parallax_speed(value: float) -> void:
	var increased_value: float = value * 1.5

	road_parallax.autoscroll.y = abs(increased_value)
	grass_parallax.autoscroll.y = abs(increased_value)
	fence_parallax.autoscroll.y = abs(increased_value)
	trees_parallax.autoscroll.y = abs(increased_value)
	sidewalk_parallax.autoscroll.y = abs(increased_value)


func update_camera(delta: float) -> void:
	var clamped_speed: float = clampf(player_vehicle.speed, 500.0, 850.0)
	var target_zoom: float = remap(clamped_speed, 500.0, 850.0, 1.0, 0.8)
	var target_offset: float = remap(clamped_speed, 500.0, 850.0, 0.0, -68.0)

	var weight: float = 1.0 - exp(-6.0 * delta)
	camera.zoom = camera.zoom.lerp(Vector2.ONE * target_zoom, weight)
	camera.offset.y = lerpf(camera.offset.y, target_offset, weight)


func spawn_vehicle() -> void:
	var vehicle_scene: PackedScene = get_random_vehicle()
	var vehicle: ObstacleVehicle = vehicle_scene.instantiate()

	vehicle.randomize_stats()
	vehicle.global_position.x = spawn_points.pick_random()
	vehicle.global_position.y = -500.0

	active_vehicles.append(vehicle)
	add_child(vehicle)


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

		vehicle.position.y += (vehicle.speed + player_vehicle.speed) * delta

		if vehicle.position.y > VEHICLE_DESPAWN_POINT:
			active_vehicles.remove_at(x)
			vehicle.queue_free()


func _motion_process(delta: float) -> void:
	set_parallax_speed(player_vehicle.speed)
	distance_traveled += (player_vehicle.speed / 4.0) * delta
