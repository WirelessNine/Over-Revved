extends CanvasLayer

const NUMBER_SUFFIXES: PackedStringArray = ["", "K", "M", "B"]

const ABV_STRING: String = "%.1f%s"
const NUMBER_STRING: String = "%d"
const TIME_STRING: String = "%.1f"
const HIGHSCORE_STRING: String = "HIGHSCORE: %d"

@onready var player: Player2D = %Player

@onready var highscore_label: Label = %Highscore

@onready var nitro_progress: TextureProgressBar = %NitroProgress

@onready var checkpoint_label: Label = %Checkpoint
@onready var time_label: Label = %Time
@onready var checkpoint_progress: TextureProgressBar = %CheckpointProgress

@onready var speed_label: Label = %Speed
@onready var distance_traveled_label: Label = %DistanceTraveled
@onready var score_label: Label = %Score


func _ready() -> void:
	highscore_label.text = HIGHSCORE_STRING % Globals.highscore


func _physics_process(_delta: float) -> void:
	var player_speed: float = (
		(player.speed / 4.0)
		if not player.is_nitro_active
		else (player.speed / 2.0)
	)

	speed_label.text = NUMBER_STRING % player_speed
	distance_traveled_label.text = number_abv(Globals.distance_traveled)
	score_label.text = NUMBER_STRING % Globals.score
	checkpoint_label.text = NUMBER_STRING % (Globals.checkpoint - 1)
	checkpoint_progress.value = Globals.get_next_checkpoint_progress()
	time_label.text = TIME_STRING % Globals.time_left
	nitro_progress.value = Globals.nitro


func number_abv(value: float) -> String:
	if abs(value) < 1000.0:
		return NUMBER_STRING % value

	var tier: int = 0
	var num: float = abs(value)

	while num >= 1000.0 and tier < NUMBER_SUFFIXES.size() - 1:
		num /= 1000.0
		tier += 1

	return ABV_STRING % [num, NUMBER_SUFFIXES[tier]]
