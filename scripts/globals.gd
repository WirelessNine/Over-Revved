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

var score: int = 0
var checkpoint: float = 1.0
var distance_traveled: float = 0.0
var time_left: float = 20.0
var nitro: float = 0.0

var highscore: int = 0


func _ready() -> void:
	var player := AudioStreamPlayer.new()
	add_child(player)

	player.stream = load("uid://dy5q1fhltjusf")
	player.volume_db = -5.0
	player.play()


func update_highscore() -> void:
	highscore = maxi(score, highscore)


func reset_data() -> void:
	score = 0
	distance_traveled = 0.0
	nitro = 0.0

	checkpoint = 1.0
	time_left = 20.0


func add_nitro(delta: float) -> void:
	nitro += NITRO_LOAD * delta


func remove_nitro(delta: float) -> void:
	nitro -= NITRO_USAGE * delta


func add_score() -> void:
	score += SCORE_PER_CHECKPOINT
	update_highscore()


func add_time() -> void:
	time_left += TIME_PER_CHECKPOINT


func remove_time(delta: float) -> void:
	time_left -= delta
	time_left = clampf(time_left, 0.0, 999.9)


func add_distance_traveled(delta: float, speed: float) -> void:
	distance_traveled += (speed / 4.0) * delta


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


func get_random_vehicle() -> PackedScene:
	var random_value: float = randf()

	if random_value >= 0.60:
		return VEHICLES[0]
	elif random_value >= 0.30:
		return VEHICLES[1]
	elif random_value >= 0.04:
		return VEHICLES[2]
	else:
		return VEHICLES[3]
