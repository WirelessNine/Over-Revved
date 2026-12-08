extends CanvasLayer

const NUMBER_SUFFIXES: PackedStringArray = ["", "K", "M", "B", "T", "Qa"]
const ABV_STRING: String = "%.1f%s"

@onready var speed_label: Label = %Speed
@onready var distance_traveled_label: Label = %DistanceTraveled
@onready var score_label: Label = %Score

var old_speed: float = -1.0
var old_distance_traveled: float = -1.0
var old_score: int = -1


func update(speed: float, distance_traveled: float, score: int) -> void:
	if not speed == old_speed:
		speed_label.text = "%d" % (speed / 4.0)

	if not distance_traveled == old_distance_traveled:
		distance_traveled_label.text = number_abv(distance_traveled)

	if not score == old_score:
		score_label.text = "%d" % score


func number_abv(value: float) -> String:
	if abs(value) < 1000.0:
		return "%d" % value

	var tier: int = 0
	var num: float = abs(value)

	while num >= 1000.0 and tier < NUMBER_SUFFIXES.size() - 1:
		num /= 1000.0
		tier += 1

	return ABV_STRING % [num, NUMBER_SUFFIXES[tier]]
