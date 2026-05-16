# AudioManager.gd — 音效管理 Autoload
extends Node

const SOUNDS: Dictionary = {
	pistol = preload("res://assets/sound_effect/sound_pistol.mp3"),
	footstep = preload("res://assets/sound_effect/footstep.mp3"),
}

var _ui_player: AudioStreamPlayer

func _ready() -> void:
	_ui_player = AudioStreamPlayer.new()
	add_child(_ui_player)

# ========== 公共 API ==========

var _last: Dictionary = {}

func play(name: String, pos: Vector2 = Vector2.ZERO, vol: float = 0.0, cut: bool = true) -> void:
	var stream = SOUNDS.get(name)
	if not stream:
		push_warning("AudioManager: unknown sound '%s'" % name)
		return
	if cut and _last.has(name) and is_instance_valid(_last[name]):
		_last[name].stop()
		_last[name].queue_free()
	var p = AudioStreamPlayer2D.new()
	p.stream = stream
	p.global_position = pos
	p.volume_db = vol
	p.finished.connect(p.queue_free)
	get_tree().current_scene.add_child(p)
	p.play()
	if cut:
		_last[name] = p

func stop(name: String) -> void:
	if _last.has(name) and is_instance_valid(_last[name]):
		_last[name].stop()
		_last[name].queue_free()
		_last.erase(name)

func play_ui(name: String) -> void:
	"""播放 UI 音效（无位置，适合菜单/按钮）。"""
	_ui_player.stop()
	_ui_player.stream = SOUNDS.get(name)
	if _ui_player.stream:
		_ui_player.play()
