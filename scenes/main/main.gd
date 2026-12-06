extends Node

@onready var road_parallax: Parallax2D = %Road
@onready var grass_parallax: Parallax2D = %Grass
@onready var fence_parallax: Parallax2D = %Fence
@onready var trees_parallax: Parallax2D = %Trees
@onready var sidewalk_parallax: Parallax2D = %Sidewalk

@onready var player_vehicle: Player2D = %PlayerVehicle

var active_vehicles: Array[ObstacleVehicle]


func _physics_process(delta: float) -> void:
	set_parallax_speed(player_vehicle.speed)

	for x: ObstacleVehicle in active_vehicles:
		x.position.y += (x.speed + player_vehicle.speed) * delta


func set_parallax_speed(value: float) -> void:
	road_parallax.autoscroll.y = abs(value)
	grass_parallax.autoscroll.y = abs(value)
	fence_parallax.autoscroll.y = abs(value)
	trees_parallax.autoscroll.y = abs(value)
	sidewalk_parallax.autoscroll.y = abs(value)
