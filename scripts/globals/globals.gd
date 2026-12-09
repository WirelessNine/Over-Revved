extends Node

var highscore: int = 0


func set_highscore(value: int) -> void:
	highscore = maxi(value, highscore)
