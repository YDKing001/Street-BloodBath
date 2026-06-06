# src/player/CameraShake.gd
extends Camera2D

var _shake_tween: Tween


func apply_shake(intensity: float = 1.0, duration: float = 0.05) -> void:
	if _shake_tween and _shake_tween.is_valid():
		_shake_tween.kill()

	offset = Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity))

	_shake_tween = create_tween()
	_shake_tween.tween_property(self, "offset", Vector2.ZERO, duration)
