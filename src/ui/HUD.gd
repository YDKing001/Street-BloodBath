# src/ui/HUD.gd
extends CanvasLayer

@onready var health_label: Label = $Panel/HealthLabel
@onready var ammo_label: Label = $Panel/AmmoLabel
@onready var reload_bar: ProgressBar = $Panel/ReloadBar
@onready var reload_timer: Timer = $ReloadTimer
@onready var time_label: Label = $Panel/TimeLabel
@onready var money_label: Label = $Panel/MoneyLabel

func _ready() -> void:
	reload_bar.hide()

	var player: Node = get_tree().get_first_node_in_group("player")
	if player:
		player.health_changed.connect(_on_health_changed)
		player.player_died.connect(_on_player_died)
		player.money_changed.connect(_on_money_changed)
		if player.weapon:
			player.weapon.ammo_changed.connect(_on_ammo_changed)
			player.weapon.reload_started.connect(_on_reload_started)
			player.weapon.reload_finished.connect(_on_reload_finished)
		_on_health_changed(player.health, player.max_health)
		_on_money_changed(player.money)

	if TimeManager:
		TimeManager.time_changed.connect(_on_time_changed)
		_on_time_changed(TimeManager.day, TimeManager.time_of_day, TimeManager.game_minute)

func _on_time_changed(day: int, _tod: int, _minute: int) -> void:
	time_label.text = "第%d天 %s %s" % [day, TimeManager.tod_string(), TimeManager.time_string()]

func _on_health_changed(current: int, max_hp: int) -> void:
	health_label.text = "生命: %d / %d" % [current, max_hp]

func _on_ammo_changed(current: int, max_ammo: int) -> void:
	ammo_label.text = "弹药: %d / %d" % [current, max_ammo]

func _on_reload_started(reload_time: float) -> void:
	reload_bar.show()
	reload_bar.max_value = reload_time
	reload_bar.value = 0
	reload_timer.wait_time = reload_time
	reload_timer.start()

func _on_reload_finished() -> void:
	reload_bar.hide()
	reload_timer.stop()

func _on_player_died() -> void:
	health_label.text = "生命: 0 / 5——你死了"

func _on_money_changed(amount: int) -> void:
	money_label.text = "$%d" % amount

func _process(_delta: float) -> void:
	if reload_timer.time_left > 0:
		reload_bar.value = reload_bar.max_value - reload_timer.time_left
