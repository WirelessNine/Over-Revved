extends CanvasLayer

const NUMBER_SUFFIXES: PackedStringArray = ["", "K", "M", "B", "T", "Qa"]
const ABV_STRING: String = "%.1f%s"

@onready var speed_label: Label = %Speed
@onready var distance_traveled_label: Label = %DistanceTraveled
@onready var score_label: Label = %Score
@onready var checkpoint_label: Label = %Checkpoint
@onready var checkpoint_progress: TextureProgressBar = %CheckpointProgress
@onready var time_label: Label = %Time
@onready var nitro_progress: TextureProgressBar = %NitroProgress


func update(
	speed: float,
	distance_traveled: float,
	score: int,
	checkpoint: int,
	progress: float,
	time_left: float,
	nitro: float,
) -> void:
	speed_label.text = "%d" % (speed / 4.0)
	distance_traveled_label.text = number_abv(distance_traveled)
	score_label.text = "%d" % score
	checkpoint_label.text = "%d" % checkpoint
	checkpoint_progress.value = progress
	time_label.text = "%.1f" % time_left
	nitro_progress.value = nitro


func number_abv(value: float) -> String:
	if abs(value) < 1000.0:
		return "%d" % value

	var tier: int = 0
	var num: float = abs(value)

	while num >= 1000.0 and tier < NUMBER_SUFFIXES.size() - 1:
		num /= 1000.0
		tier += 1

	return ABV_STRING % [num, NUMBER_SUFFIXES[tier]]
