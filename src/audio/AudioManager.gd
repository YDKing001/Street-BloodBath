# AudioManager.gd — 音效管理 Autoload
extends Node

var SOUNDS: Dictionary = {
	pistol = preload("res://assets/sound_effect/sound_pistol.mp3"),
	footstep = preload("res://assets/sound_effect/footstep.mp3"),
	reload = preload("res://assets/sound_effect/sound_reload.mp3"),
	jam1 = preload("res://assets/sound_effect/jam01_sound.mp3"),
	jam2 = preload("res://assets/sound_effect/jam02_sound.mp3"),
	street = preload("res://assets/sound_effect/streetBgm_sound.mp3"),
	AK_fire = preload("res://assets/sound_effect/AK_fire.mp3"),
	AK_reload = preload("res://assets/sound_effect/AK_reload.mp3"),
	M4_fire = preload("res://assets/sound_effect/M4_fire.mp3"),
	M4_reload = preload("res://assets/sound_effect/M4_reload.mp3"),
	SG_fire = preload("res://assets/sound_effect/SG_fire.mp3"),
	SG_reload = preload("res://assets/sound_effect/SG_reload.mp3"),
	enemy_hit1 = preload("res://assets/sound_effect/bulletIHit01.mp3"),
	enemy_hit2 = preload("res://assets/sound_effect/bulletHit02.mp3"),
	enemy_death = preload("res://assets/sound_effect/enemyDeath01.mp3"),
	player_death = preload("res://assets/sound_effect/playerDeath.mp3"),
	dollor_earn = preload("res://assets/sound_effect/dollorEarn.mp3"),
	empty_magazine = preload("res://assets/sound_effect/emptyMagazine.mp3"),
	hit_rock = preload("res://assets/sound_effect/hitRock.mp3"),
	hit_metal = preload("res://assets/sound_effect/hitMetal.mp3"),
	breaking_glass = preload("res://assets/sound_effect/breaking_glass.mp3"),
}

var _ui_player: AudioStreamPlayer
var _bgm_player: AudioStreamPlayer    # BGM专用
var _ambient_player: AudioStreamPlayer # 环境音（街道噪音）
var _combat_player: AudioStreamPlayer  # 战斗BGM
var _combat_timer: float = 0.0
var _in_combat: bool = false
const COMBAT_TIMEOUT: float = 5.0

func _ready() -> void:
	_ui_player = AudioStreamPlayer.new()
	_ui_player.volume_db = -3.0
	_ui_player.bus = &"Master"
	add_child(_ui_player)

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.volume_db = -6.0
	_bgm_player.finished.connect(_bgm_player.play)  # 循环
	add_child(_bgm_player)

	_ambient_player = AudioStreamPlayer.new()
	_ambient_player.volume_db = -10.0
	add_child(_ambient_player)

	_combat_player = AudioStreamPlayer.new()
	_combat_player.finished.connect(_combat_player.play)  # 循环
	_combat_player.volume_db = -80
	add_child(_combat_player)

	# 任务音效
	var qa := load("res://assets/sound_effect/quest_accept.wav")
	if qa:
		SOUNDS["quest_accept"] = qa
	var qc := load("res://assets/sound_effect/quest_complete.wav")
	if qc:
		SOUNDS["quest_complete"] = qc

	# 技能音效
	var skill_sounds := {
		"level_up": "res://assets/sound_effect/level_up.wav",
		"regen_tick": "res://assets/sound_effect/regen_tick.wav",
		"blood_rush": "res://assets/sound_effect/blood_rush.wav",
		"revival": "res://assets/sound_effect/revival.wav",
	}
	for key in skill_sounds:
		var snd = load(skill_sounds[key])
		if snd:
			SOUNDS[key] = snd

	# 背景音乐（独立 _bgm_player，不受环境音 stop_ambient 影响）
	if ResourceLoader.exists("res://assets/sound_effect/street_bgm_light.wav"):
		var bgm := load("res://assets/sound_effect/street_bgm_light.wav")
		if bgm:
			SOUNDS["street_bgm"] = bgm
			_bgm_player.stream = bgm
			_bgm_player.play()
	if ResourceLoader.exists("res://assets/sound_effect/street_bgm_combat.wav"):
		var cbm := load("res://assets/sound_effect/street_bgm_combat.wav")
		if cbm:
			SOUNDS["street_bgm_combat"] = cbm
			_combat_player.stream = cbm


func _process(delta: float) -> void:
	if _in_combat:
		_combat_timer -= delta
		if _combat_timer <= 0.0:
			_exit_combat()

	# 场景切换后 BGM 自动恢复
	if _bgm_player and not _bgm_player.playing:
		var p := get_tree().get_first_node_in_group("player")
		if p and not p.is_dead and SOUNDS.has("street_bgm"):
			_bgm_player.stream = SOUNDS["street_bgm"]
			_bgm_player.play()


func notify_combat() -> void:
	_combat_timer = COMBAT_TIMEOUT
	if not _in_combat:
		_enter_combat()


func _enter_combat() -> void:
	if not SOUNDS.has("street_bgm_combat"):
		return
	_in_combat = true
	_bgm_player.volume_db = -30
	_combat_player.volume_db = -6
	if not _combat_player.playing:
		_combat_player.play()


func _exit_combat() -> void:
	_in_combat = false
	_bgm_player.volume_db = -6
	_combat_player.volume_db = -80


var _last: Dictionary = {}

func play(sfx: String, pos: Vector2 = Vector2.ZERO, vol: float = 0.0, cut: bool = true, pitch: float = 1.0) -> void:
	var stream = SOUNDS.get(sfx)
	if not stream:
		return
	if cut and _last.has(sfx) and is_instance_valid(_last[sfx]):
		_last[sfx].stop()
		_last[sfx].queue_free()
	var p = AudioStreamPlayer2D.new()
	p.stream = stream
	p.global_position = pos
	p.volume_db = vol
	p.pitch_scale = pitch
	p.finished.connect(p.queue_free)
	get_tree().current_scene.add_child(p)
	p.play()
	if cut:
		_last[sfx] = p


func stop(sfx: String) -> void:
	if _last.has(sfx) and is_instance_valid(_last[sfx]):
		_last[sfx].stop()
		_last[sfx].queue_free()
		_last.erase(sfx)


func play_ui(sfx: String) -> void:
	_ui_player.stop()
	_ui_player.stream = SOUNDS.get(sfx, null)
	if _ui_player.stream:
		_ui_player.play()
	else:
		print("[AudioManager] play_ui MISSING: ", sfx)


func start_ambient(sfx: String) -> void:
	"""播放循环环境音（街道噪音等，不影响BGM）。"""
	var stream = SOUNDS.get(sfx)
	if not stream:
		return
	if _ambient_player.playing:
		return
	_ambient_player.stream = stream
	_ambient_player.play()


func stop_ambient() -> void:
	"""停止环境音（场景切换时 TrafficManager 调用，不影响BGM）。"""
	_ambient_player.stop()
