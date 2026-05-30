# src/enemies/EnemyBase.gd
extends CharacterBody2D

@export var max_health: int = 100
@export var move_speed: float = 100.0
@export var detect_range: float = 400.0
@export var shoot_range: float = 400.0
@export var shoot_interval: float = 1.0
@export var damage: int = 10
@export var faction: String = "faction_gang"
@export var money_drop: int = 10
@export var muzzle_distance: float = 28.0
@export var loot_pool: Array[Dictionary] = []
@export var is_hostile: bool = false
@export var hear_range: float = 800.0
@export var dialogue_lines: Array = []
@export var npc_name: String = ""

var health: int = max_health
var can_shoot: bool = true
var target: Node2D = null
var is_dying: bool = false
var _rolling: bool = false
var _invincible: bool = false
var _ammo: int = 7
var _reloading: bool = false
var _strafe_dir: int = 1
var _charge_frames: int = 0
var _lock_move_dir: Vector2 = Vector2.ZERO
var _lock_move_frames: int = 0
var _bubble: Node2D = null
var _name_label: Label
var _has_barked: bool = false

@onready var anim: AnimationController = $AnimationController
@onready var muzzle_marker: Marker2D = $MuzzleMarker
@onready var shoot_timer: Timer = $ShootTimer

var bullet_scene: PackedScene = preload("res://src/bullets/Bullet.tscn")
var shell_scene: PackedScene = preload("res://src/weapons/Shell.tscn")
var loot_bag_scene: PackedScene = preload("res://src/level/EnemyLootBag.tscn")
var blood_scene: PackedScene = preload("res://src/level/BloodDecal.tscn")
var bubble_scene: PackedScene = preload("res://src/dialogue/DialogueBubble.tscn")

signal enemy_died()

func _ready() -> void:
	add_to_group(faction)
	add_to_group("enemies")
	shoot_timer.wait_time = shoot_interval

	if npc_name != "":
		_name_label = Label.new()
		_name_label.text = npc_name
		_name_label.size = Vector2(100, 20)
		_name_label.position = Vector2(-50, -80)
		_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name = str(get_instance_id())
		call_deferred("add_child", _name_label)
		_name_label.hide()

func _process(_delta: float) -> void:
	if is_dying or is_hostile:
		if _name_label:
			_name_label.hide()
		if _bubble:
			_bubble.queue_free()
			_bubble = null
		return

	var player: Node = get_tree().get_first_node_in_group("player")
	if not player:
		return
	var dist: float = global_position.distance_to(player.global_position)
	if dist < 60:
		if _name_label:
			_name_label.show()
		if Input.is_action_just_pressed("interact"):
			interact()
	else:
		if _name_label:
			_name_label.hide()

func _physics_process(_delta: float) -> void:
	if is_dying or _rolling or _reloading:
		return

	if not is_hostile:
		velocity = Vector2.ZERO
		move_and_slide()
		var p = get_tree().get_first_node_in_group("player")
		if p:
			anim.sprite.flip_h = p.global_position.x < global_position.x
		anim.play_idle()
		return

	if target == null:
		_find_target()
		velocity = Vector2.ZERO
		move_and_slide()
		anim.play_idle()
		return

	var dist: float = global_position.distance_to(target.global_position)
	var dir: Vector2 = (target.global_position - global_position).normalized()
	anim.update_facing(Vector2.ZERO, dir)
	muzzle_marker.position = dir * muzzle_distance

	var can_see: bool = _has_line_of_sight(dir, dist)

	if _charge_frames > 0:
		_charge_frames -= 1
		velocity = dir * move_speed
		move_and_slide()
		anim.play_walk(dir)
	elif dist > shoot_range:
		velocity = dir * move_speed
		move_and_slide()
		anim.play_walk(dir)
	elif dist <= shoot_range and can_shoot and can_see:
		velocity = Vector2.ZERO
		move_and_slide()
		anim.play_shoot(dir)
		_shoot()
	elif dist <= shoot_range and not can_see:
		if _lock_move_frames <= 0:
			var flank = Vector2(-dir.y, dir.x) * _strafe_dir
			if _blocked_ahead(dir):
				if not _blocked_ahead(flank):
					_lock_move_dir = flank
				elif not _blocked_ahead(-flank):
					_strafe_dir *= -1
					_lock_move_dir = -flank
				else:
					_lock_move_dir = -dir
			else:
				_lock_move_dir = dir
			_lock_move_frames = 30
		_lock_move_frames -= 1
		velocity = _lock_move_dir * move_speed
		move_and_slide()
		anim.play_walk(_lock_move_dir)
	elif dist < shoot_range * 0.5:
		velocity = -dir * move_speed * 0.5
		move_and_slide()
		anim.play_walk(dir)
	else:
		velocity = Vector2.ZERO
		move_and_slide()
		anim.play_idle()

func _blocked_ahead(dir: Vector2) -> bool:
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(global_position, global_position + dir * 50, 1)
	query.exclude = [self]
	return not space_state.intersect_ray(query).is_empty()

func _has_line_of_sight(dir: Vector2, dist: float) -> bool:
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(global_position, global_position + dir * dist, 1 | 2)
	query.exclude = [self]
	var result = space_state.intersect_ray(query)
	if result.is_empty():
		return true
	var collider = result.collider
	return collider == target

func _find_target() -> void:
	var nearest_dist: float = detect_range
	var nearest_target: Node2D = null

	for ef in ["faction_player", "faction_police", "faction_gang"]:
		if ef == faction:
			continue
		for enemy in get_tree().get_nodes_in_group(ef):
			if enemy == self:
				continue
			var d: float = global_position.distance_to(enemy.global_position)
			if d < nearest_dist:
				nearest_dist = d
				nearest_target = enemy
	target = nearest_target

func _shoot() -> void:
	can_shoot = false
	_ammo -= 1
	var bullet: Area2D = bullet_scene.instantiate()
	bullet.position = muzzle_marker.global_position
	if target:
		bullet.direction = (target.global_position - muzzle_marker.global_position).normalized()
	else:
		bullet.direction = Vector2(1, 0)
	bullet.damage = damage
	bullet.shooter_faction = faction
	bullet.shooter = self
	get_tree().current_scene.add_child(bullet)
	_eject_shell()
	AudioManager.play("pistol", muzzle_marker.global_position, 0.0, false)
	_broadcast_gunshot(muzzle_marker.global_position)

	if not _has_barked:
		_has_barked = true
		var barks: Array = get("combat_barks") if "combat_barks" in self else []
		if not barks.is_empty() and _bubble == null:
			var d: DialogueData = DialogueData.new()
			d.speaker_name = npc_name
			d.text = barks[randi() % barks.size()]
			d.next_id = -1
			_bubble = bubble_scene.instantiate()
			add_child(_bubble)
			_bubble.start([d])
			_bubble.dialogue_finished.connect(_on_dialogue_finished)

	if _ammo <= 0:
		_start_reload()
	else:
		shoot_timer.start()
		await shoot_timer.timeout
		can_shoot = true

func _broadcast_gunshot(origin: Vector2) -> void:
	SoundManager.emit_sound(origin, 800.0)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy == self or not enemy.has_method("hear_gunshot"):
			continue
		var d: float = origin.distance_to(enemy.global_position)
		if d <= enemy.hear_range:
			enemy.hear_gunshot(origin)

func hear_gunshot(_origin: Vector2) -> void:
	if is_hostile or is_dying:
		return
	is_hostile = true
	if not _has_barked:
		_has_barked = true
		var barks: Array = get("combat_barks") if "combat_barks" in self else []
		if not barks.is_empty() and _bubble == null:
			var d: DialogueData = DialogueData.new()
			d.speaker_name = npc_name
			d.text = barks[randi() % barks.size()]
			d.next_id = -1
			_bubble = bubble_scene.instantiate()
			add_child(_bubble)
			_bubble.start([d])
			_bubble.dialogue_finished.connect(_on_dialogue_finished)
	if _bubble:
		_bubble.queue_free()
		_bubble = null
	if _name_label:
		_name_label.hide()

func _eject_shell() -> void:
	var dir: Vector2 = (target.global_position - global_position).normalized() if target else Vector2(1, 0)
	var shell = shell_scene.instantiate()
	var eject_pos = muzzle_marker.global_position - dir * 12
	shell.global_position = eject_pos + Vector2(randf_range(-4, 4), randf_range(-4, 4))
	shell.z_index = 5
	get_tree().current_scene.add_child(shell)

	var side = Vector2(-dir.y, dir.x) * (1.0 if randf() > 0.5 else -1.0)
	var tween = shell.create_tween()
	tween.set_parallel()
	tween.tween_property(shell, "position", shell.position + side * 20 + Vector2(0, -12), 0.3)
	tween.tween_property(shell, "rotation", randf_range(8, 15) * side.x, 0.5)
	var fade = shell.create_tween()
	fade.tween_interval(0.5)
	fade.tween_property(shell, "modulate:a", 0.0, 0.4)
	fade.tween_callback(shell.queue_free)

func _on_shot_missed() -> void:
	_charge_frames = 30

func _start_reload() -> void:
	_reloading = true
	var dir = (target.global_position - global_position).normalized() if target else Vector2(1, 0)
	AudioManager.play("reload", global_position)
	anim.play_reload(dir)
	await get_tree().create_timer(1.0).timeout
	_ammo = 7
	_reloading = false
	can_shoot = true

func interact() -> void:
	if is_dying or is_hostile:
		return
	if _bubble != null:
		_bubble.advance()
		return

	var lines: Array = dialogue_lines
	if lines.is_empty():
		var fallback: DialogueData = DialogueData.new()
		fallback.speaker_name = npc_name
		fallback.text = "..."
		fallback.next_id = -1
		lines = [fallback]

	_bubble = bubble_scene.instantiate()
	add_child(_bubble)
	_bubble.start(lines)
	_bubble.dialogue_finished.connect(_on_dialogue_finished)

func _on_dialogue_finished() -> void:
	_bubble = null

func take_damage(amount: int) -> void:
	if is_dying or _invincible:
		return
	if not is_hostile:
		hear_gunshot(global_position)
	DamageManager.spawn(amount, global_position)
	health -= amount
	var dir = (target.global_position - global_position).normalized() if target else Vector2(1, 0)

	if health <= 0:
		die()
		return

	anim.play_hit()
	_flash_red()
	if randf() < 0.6 and anim.sprite.sprite_frames.has_animation("fangun_right"):
		_do_roll(dir)


func _flash_red() -> void:
	anim.sprite.modulate = Color.RED
	var t := create_tween()
	t.tween_property(anim.sprite, "modulate", Color.WHITE, 0.15)

func _do_roll(dir: Vector2) -> void:
	_rolling = true
	_invincible = true
	anim.play_roll(dir)
	var elapsed: float = 0
	const ROLL_TIME: float = 0.45
	const ROLL_SPEED: float = 180.0
	while elapsed < ROLL_TIME:
		var step = dir * ROLL_SPEED * get_physics_process_delta_time()
		move_and_collide(step)
		elapsed += get_physics_process_delta_time()
		await get_tree().physics_frame
	_rolling = false
	_invincible = false

func die() -> void:
	is_dying = true
	collision_layer = 0
	collision_mask = 0
	$HurtBox.set_deferred("monitoring", false)
	$HeadBox.set_deferred("monitoring", false)
	$CollisionShape2D.set_deferred("disabled", true)
	enemy_died.emit()
	anim.play_dead()
	call_deferred("_cleanup")

func _cleanup() -> void:
	set_physics_process(false)

	var blood: Sprite2D = blood_scene.instantiate()
	blood.global_position = global_position
	get_tree().current_scene.add_child(blood)

	var bag: Area2D = loot_bag_scene.instantiate()
	bag.global_position = global_position
	bag.money_amount = money_drop
	bag.faction = faction

	if target and target.is_in_group("player"):
		for entry in loot_pool:
			if randf() < entry.get("chance", 1.0):
				var qty: int = randi_range(entry.get("min_qty", 1), entry.get("max_qty", 1))
				if qty > 0:
					bag.loot_items.append({ "item": entry.get("item"), "quantity": qty })

	get_tree().current_scene.add_child(bag)

	await get_tree().create_timer(2.0).timeout
	queue_free()
