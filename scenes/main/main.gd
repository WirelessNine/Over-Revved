extends Node

@onready var road_parallax: Parallax2D = %Road
@onready var grass_parallax: Parallax2D = %Grass
@onready var fence_parallax: Parallax2D = %Fence
@onready var trees_parallax: Parallax2D = %Trees
@onready var sidewalk_parallax: Parallax2D = %Sidewalk

@onready var player_vehicle: Player2D = %PlayerVehicle


func _physics_process(_delta: float) -> void:
	set_parallax_speed(player_vehicle.speed)


func set_parallax_speed(value: float) -> void:
	road_parallax.autoscroll.y = abs(value)
	grass_parallax.autoscroll.y = abs(value)
	fence_parallax.autoscroll.y = abs(value)
	trees_parallax.autoscroll.y = abs(value)
	sidewalk_parallax.autoscroll.y = abs(value)
