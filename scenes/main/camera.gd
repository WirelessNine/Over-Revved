class_name ShakeCamera2D
extends Camera2D

const SHAKE_FADE: float = 5.0

var constant_shake: float
var shake_strength: float


func _process(delta: float) -> void:
	var total_shake: float = constant_shake + shake_strength

	if shake_strength > 0.0:
		shake_strength = lerpf(shake_strength, 0.0, SHAKE_FADE * delta)

		if shake_strength < 0.1:
			shake_strength = 0.0

	if total_shake > 0.0:
		var strongest_shake: float = maxf(constant_shake, shake_strength)

		offset = Vector2(
			randf_range(-strongest_shake, strongest_shake),
			randf_range(-strongest_shake, strongest_shake),
		)
	else:
		offset = Vector2.ZERO
