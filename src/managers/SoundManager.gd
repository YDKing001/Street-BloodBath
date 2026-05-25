# src/managers/SoundManager.gd — 声音事件管理 (迈阿密热线连锁反应)
extends Node

signal sound_heard(position: Vector2, range: float)

func emit_sound(position: Vector2, sound_range: float) -> void:
	sound_heard.emit(position, sound_range)
