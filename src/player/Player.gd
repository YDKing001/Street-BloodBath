# src/player/Player.gd
extends CharacterBody2D

var faction: String = "faction_player"

@export var move_speed: float = 200.0
@export var sprint_multiplier: float = 1.5
@export var max_health: int = 100
@export var invincible_time: float = 0.5
@export var muzzle_distance: float = 28.0

var health: int = max_health
var is_invincible: bool = false
var money: int = 0
var _just_picked_up: bool = false
var is_dead: bool = false
var _walking: bool = false
var _foot_timer: float = 0
var _aim_dir: Vector2 = Vector2(1, 0)
var _shoot_triggered: bool = false
const FOOTSTEP_INTERVAL: float = 0.35

var backpack: Array = []
var equipment: Dictionary = { "helmet": null, "weapon": null, "vest": null, "throwable": null }
var head_armor: int = 0
var head_armor_max: int = 30
var head_armor_durability: int = 0
var body_armor: int = 0
var body_armor_max: int = 60
var body_armor_durability: int = 0
@export var backpack_size: int = 25

var weapon: Node2D
var current_throwable: PackedScene

# 换弹进度条
@export var reload_bar_size: Vector2 = Vector2(28, 28)
@export var reload_bar_offset: Vector2 = Vector2(10, -50)
@export var reload_bar_thickness: float = 0.2
var reload_elapsed: float = 0.0
var reload_duration: float = 0.0
var reload_progress: TextureProgressBar

var _next_hit_is_head: bool = false

@onready var anim: AnimationController = $AnimationController
@onready var muzzle_marker: Marker2D = $MuzzleMarker
@onready var hurt_timer: Timer = $HurtTimer
@onready var crosshair: Node2D = $Crosshair
@onready var gun_fx: Node2D = $GunFX

signal health_changed(current: int, max_hp: int)
signal player_died()
signal money_changed(current: int)
signal backpack_changed(slot_index: int)
signal equipment_changed(slot_type: String)

func _ready() -> void:
	add_to_group("player")
	add_to_group(faction)
	backpack.resize(backpack_size)

	var pistol_item: ItemData = load("res://resources/items/pistol.tres")
	var ammo_item: ItemData = load("res://resources/items/pistol_ammo.tres")
	var helmet_item: ItemData = load("res://resources/items/helmet_basic.tres")
	var vest_item: ItemData = load("res://resources/items/bulletproof_vest_level3.tres")
	var frag_item: ItemData = load("res://resources/items/throwables/frag_grenade.tres")
	var smoke_item: ItemData = load("res://resources/items/throwables/smoke_grenade.tres")
	var flash_item: ItemData = load("res://resources/items/throwables/flashbang.tres")
	var molotov_item: ItemData = load("res://resources/items/throwables/molotov.tres")
	_try_add_item(pistol_item, 1)
	_try_add_item(ammo_item, 30)
	_try_add_item(helmet_item, 1)
	_try_add_item(vest_item, 1)
	_try_add_item(frag_item, 1)
	_try_add_item(smoke_item, 1)
	_try_add_item(flash_item, 1)
	_try_add_item(molotov_item, 1)

	if GameState:
		GameState.apply_to_player(self)
		call_deferred("_restore_enemies")

	if has_node("HeadBox"):
		$HeadBox.area_entered.connect(_on_headbox_area_entered)
	if has_node("HurtBox"):
		$HurtBox.area_entered.connect(_on_hurtbox_area_entered)

	health_changed.emit(health, max_health)
	money_changed.emit(money)
	_setup_camera_limits()
	_setup_reload_progress()

func _setup_camera_limits() -> void:
	var bg = get_tree().current_scene.get_node_or_null("Bg") as Sprite2D
	if not bg or not bg.texture:
		return
	var half: Vector2 = bg.texture.get_size() / 2.0
	var cam: Camera2D = $Camera2D
	cam.limit_left = bg.global_position.x - half.x
	cam.limit_right = bg.global_position.x + half.x
	cam.limit_top = bg.global_position.y - half.y
	cam.limit_bottom = bg.global_position.y + half.y


func _make_ring_tex(size: int, thickness: int) -> ImageTexture:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var cx: float = float(size) / 2.0
	var cy: float = float(size) / 2.0
	var outer_r: float = cx - 1.0
	var inner_r: float = outer_r - float(thickness)
	for y in size:
		for x in size:
			var dx: float = float(x) - cx
			var dy: float = float(y) - cy
			var d: float = sqrt(dx * dx + dy * dy)
			if d <= outer_r and d >= inner_r:
				img.set_pixel(x, y, Color(1, 1, 1, 1))
	return ImageTexture.create_from_image(img)


func _setup_reload_progress() -> void:
	var tex_size: int = max(int(reload_bar_size.x), int(reload_bar_size.y))
	var thickness: int = max(2, int(tex_size * reload_bar_thickness))
	var ring_tex: ImageTexture = _make_ring_tex(tex_size, thickness)
	var rp := TextureProgressBar.new()
	rp.name = "ReloadProgress"
	rp.texture_under = ring_tex
	rp.texture_progress = ring_tex
	rp.tint_under = Color(1, 1, 1, 0.2)
	rp.tint_progress = Color(1, 1, 1, 0.9)
	rp.fill_mode = 4
	rp.radial_initial_angle = 90.0
	rp.nine_patch_stretch = false
	rp.min_value = 0.0
	rp.max_value = 100.0
	rp.value = 0.0
	rp.size = reload_bar_size
	rp.position = reload_bar_offset
	rp.visible = false
	rp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rp.z_index = 50
	add_child(rp)
	reload_progress = rp


func _process(delta: float) -> void:
	if is_dead:
		return
	if reload_progress and reload_progress.visible:
		reload_elapsed += delta
		var p: float = min(reload_elapsed / reload_duration, 1.0)
		reload_progress.value = p * 100.0


func _physics_process(_delta: float) -> void:
	if is_dead:
		return

	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var speed: float = move_speed
	if Input.is_action_pressed("sprint"):
		speed *= sprint_multiplier
		anim.sprite.speed_scale = 1.5
	else:
		anim.sprite.speed_scale = 1.0
	if not Input.is_action_pressed("shoot"):
		velocity = input_dir.normalized() * speed
		move_and_slide()

	if input_dir.length() > 0.1:
		if not _walking:
			_walking = true
			_foot_timer = 0
		_foot_timer -= _delta
		if _foot_timer <= 0:
			_foot_timer = FOOTSTEP_INTERVAL
			AudioManager.play("footstep", global_position)
	else:
		if _walking:
			_walking = false
			AudioManager.stop("footstep")

	if LockOnManager.locked_target:
		_aim_dir = (LockOnManager.locked_target.global_position - global_position).normalized()
	else:
		_aim_dir = (get_global_mouse_position() - global_position).normalized()
	var aim_dir = _aim_dir

	if weapon and weapon.has_method("update_muzzle"):
		weapon.update_muzzle(aim_dir)

	anim.update_facing(input_dir, aim_dir)

	if Input.is_action_pressed("shoot") and weapon and not _ui_open():
		var mp: Vector2 = weapon.get_muzzle_pos() if weapon.has_method("get_muzzle_pos") else muzzle_marker.global_position
		if _shoot_triggered:
			weapon.shoot(faction, mp, aim_dir)
			anim.play_shoot(aim_dir)
	else:
		_shoot_triggered = false
	if not Input.is_action_pressed("shoot"):
		if weapon and weapon.is_reloading and input_dir.length() > 0.1:
			if weapon.has_method("stop_reload"):
				weapon.stop_reload()
			anim.cancel_action()
		if input_dir.length() > 0.1:
			anim.play_walk(input_dir)
		else:
			anim.play_idle()

	if Input.is_action_just_pressed("reload") and weapon:
		weapon.reload()


func _ui_open() -> bool:
	return get_tree().get_first_node_in_group("inventory_ui") != null or get_tree().get_first_node_in_group("container_ui") != null


func _input(event: InputEvent) -> void:
	if is_dead:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_MIDDLE and event.pressed:
		LockOnManager.try_toggle_lock(get_global_mouse_position())

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if _ui_open():
			return
		if crosshair.try_show_aim():
			_shoot_triggered = true
		return

	if event.is_action_pressed("drop_weapon") and weapon and weapon.weapon_data:
		if _just_picked_up:
			_just_picked_up = false
			return
		_drop_weapon(weapon.weapon_data, global_position)
		weapon.queue_free()
		weapon = null
		anim.weapon_prefix = ""
		equipment["weapon"] = null
		equipment_changed.emit("weapon")

	if event.is_action_pressed("throw_grenade"):
		_throw_current_grenade()


func _throw_current_grenade() -> void:
	if not current_throwable:
		return
	var throwable: Area2D = current_throwable.instantiate()
	var dir := _aim_dir
	throwable.throw(global_position, dir)
	get_tree().current_scene.add_child(throwable)
	current_throwable = null


func _near_interactable() -> bool:
	for ww in get_tree().get_nodes_in_group("world_weapons"):
		if ww is Area2D and global_position.distance_to(ww.global_position) < 60:
			return true
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy is CharacterBody2D and not enemy.get("is_dying") and not enemy.get("is_hostile"):
			if global_position.distance_to(enemy.global_position) < 60:
				return true
	for obj in get_tree().get_nodes_in_group("interactable"):
		if obj is Node2D and global_position.distance_to(obj.global_position) < 60:
			return true
	return false


func _on_headbox_area_entered(_area: Area2D) -> void:
	_next_hit_is_head = true


func _on_hurtbox_area_entered(_area: Area2D) -> void:
	_next_hit_is_head = false


func take_damage(amount: int, _attacker_pos: Vector2 = Vector2.ZERO, _knockback_force: float = 5.0) -> void:
	if is_invincible or is_dead:
		return
	AudioManager.play("enemy_hit1" if randf() < 0.5 else "enemy_hit2", global_position, 0.0, false)
	var hud: Node = get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("flash_damage"):
		hud.flash_damage()

	var is_head: bool = _next_hit_is_head
	_next_hit_is_head = false

	var actual: int = amount
	if is_head:
		if head_armor > 0 and head_armor_durability > 0:
			var reduction_cap: float = 0.30
			var armor_ratio: float = float(head_armor) / float(head_armor_max)
			var reduction: float = armor_ratio * reduction_cap
			actual = int(ceil(float(amount) * (1.0 - reduction)))
			head_armor_durability = max(0, head_armor_durability - amount)
			if head_armor_durability <= 0:
				head_armor_durability = 0
				head_armor = 0
				equipment["helmet"] = null
			equipment_changed.emit("helmet")
	else:
		if body_armor > 0 and body_armor_durability > 0:
			var reduction_cap: float = 0.60
			var armor_ratio: float = float(body_armor) / float(body_armor_max)
			var reduction: float = armor_ratio * reduction_cap
			actual = int(ceil(float(amount) * (1.0 - reduction)))
			body_armor_durability = max(0, body_armor_durability - amount)
			if body_armor_durability <= 0:
				body_armor_durability = 0
				body_armor = 0
				equipment["vest"] = null
			equipment_changed.emit("vest")

	DamageManager.spawn(actual, global_position)
	health -= actual
	is_invincible = true
	hurt_timer.start(invincible_time)

	anim.play_hit()

	health_changed.emit(health, max_health)
	if GameState:
		GameState.save_player(self)
	if health <= 0:
		die()

func die() -> void:
	if is_dead:
		return
	is_dead = true
	AudioManager.play("player_death", global_position, 0.0, false)
	if crosshair and crosshair.has_method("enter_ui_mode"):
		crosshair.enter_ui_mode()
	collision_layer = 0
	collision_mask = 0
	$HurtBox.set_deferred("monitoring", false)
	$CollisionShape2D.set_deferred("disabled", true)
	if reload_progress:
		reload_progress.visible = false
		reload_progress.value = 0.0
		reload_elapsed = 0.0
	player_died.emit()
	anim.play_dead()
	call_deferred("_player_cleanup")

func _player_cleanup() -> void:
	set_physics_process(false)
	await get_tree().create_timer(1.5).timeout
	var death_screen: CanvasLayer = get_tree().get_first_node_in_group("death_screen")
	if death_screen:
		death_screen.show_death()

func _on_hurt_timer_timeout() -> void:
	is_invincible = false

func heal(amount: int) -> void:
	health = min(health + amount, max_health)
	health_changed.emit(health, max_health)
	if GameState:
		GameState.save_player(self)

func add_money(amount: int) -> void:
	money += amount
	money_changed.emit(money)
	if GameState:
		GameState.save_player(self)

func spend_money(amount: int) -> bool:
	if money >= amount:
		money -= amount
		money_changed.emit(money)
		if GameState:
			GameState.save_player(self)
		return true
	return false

func get_item(slot_index: int):
	if slot_index < 0 or slot_index >= backpack_size:
		return null
	var slot = backpack[slot_index]
	if slot == null:
		return null
	return { "item": slot.item, "quantity": slot.quantity }

func _try_add_item(item: ItemData, quantity: int = 1) -> bool:
	if quantity <= 0 or not item:
		return false

	if item.stackable:
		for i in range(backpack_size):
			var slot = backpack[i]
			if slot != null and slot.item == item and slot.quantity < item.max_stack:
				var space = item.max_stack - slot.quantity
				var add_qty = min(quantity, space)
				slot.quantity += add_qty
				backpack_changed.emit(i)
				quantity -= add_qty
				if quantity <= 0:
					return true

	while quantity > 0:
		var added = false
		for i in range(backpack_size):
			if backpack[i] == null:
				var qty = 1
				if item.stackable:
					qty = min(quantity, item.max_stack)
				backpack[i] = { "item": item, "quantity": qty }
				backpack_changed.emit(i)
				quantity -= qty
				added = true
				break
		if not added:
			return false

	return true

func _remove_item(slot_index: int, quantity: int = 1) -> bool:
	if slot_index < 0 or slot_index >= backpack_size:
		return false
	var slot = backpack[slot_index]
	if slot == null or quantity <= 0:
		return false
	slot.quantity -= quantity
	if slot.quantity <= 0:
		backpack[slot_index] = null
	backpack_changed.emit(slot_index)
	return true

func _use_item(slot_index: int) -> void:
	var slot = backpack[slot_index]
	if slot == null:
		return
	var item: ItemData = slot.item as ItemData
	if item == null:
		return

	match item.item_type:
		ItemData.ItemType.CONSUMABLE:
			if item.heal_amount > 0:
				heal(item.heal_amount)
				_remove_item(slot_index, 1)
		ItemData.ItemType.AMMO:
			if weapon != null and weapon.weapon_data != null:
				var capacity = weapon.weapon_data.magazine_size
				var current = weapon.current_ammo
				if current < capacity:
					weapon.current_ammo += 1
					weapon.can_shoot = true
					weapon.ammo_changed.emit(weapon.current_ammo, capacity)
					_remove_item(slot_index, 1)
		ItemData.ItemType.ARMOR:
			# armor_value <= 30 → 头盔（头部护甲），> 30 → 防弹衣（身体护甲）
			if item.armor_value <= 30:
				if equipment["helmet"] != null:
					_unequip("helmet")
				equipment["helmet"] = item
				head_armor = item.armor_value
				head_armor_max = item.armor_value
				head_armor_durability = item.current_durability if item.current_durability >= 0 else item.durability
				_remove_item(slot_index, 1)
				equipment_changed.emit("helmet")
			else:
				if equipment["vest"] != null:
					_unequip("vest")
				equipment["vest"] = item
				body_armor = item.armor_value
				body_armor_max = item.armor_value
				body_armor_durability = item.current_durability if item.current_durability >= 0 else item.durability
				_remove_item(slot_index, 1)
				equipment_changed.emit("vest")
		ItemData.ItemType.THROWABLE:
			if equipment["throwable"] != null:
				_unequip("throwable")
			equipment["throwable"] = item
			current_throwable = item.throwable_scene
			equipment_changed.emit("throwable")
		ItemData.ItemType.WEAPON:
			if equipment["weapon"] != null:
				_unequip("weapon")
			_equip_weapon(item)
			_remove_item(slot_index, 1)
			equipment_changed.emit("weapon")

func _use_item_qty(slot_index: int, qty: int) -> void:
	var slot = backpack[slot_index]
	if slot == null:
		return
	var item: ItemData = slot.item as ItemData
	if item == null or qty <= 0:
		return
	qty = min(qty, slot.quantity)
	match item.item_type:
		ItemData.ItemType.CONSUMABLE:
			for _n in range(qty):
				if item.heal_amount > 0:
					heal(item.heal_amount)
		ItemData.ItemType.AMMO:
			if weapon != null and weapon.weapon_data != null:
				var capacity = weapon.weapon_data.magazine_size
				var bullet_total = item.restore_ammo * qty
				var need = capacity - weapon.current_ammo
				var bullets_used = min(bullet_total, need)
				var ammo_used = int(ceil(bullets_used / float(item.restore_ammo)))
				weapon.current_ammo += bullets_used
				weapon.can_shoot = true
				weapon.ammo_changed.emit(weapon.current_ammo, capacity)
				qty = ammo_used
	_remove_item(slot_index, qty)

func pickup_weapon(data: WeaponBase, saved_ammo: int = -1) -> void:
	if data == null:
		return
	_just_picked_up = true
	if weapon:
		_drop_weapon(weapon.weapon_data, global_position + Vector2(30, 0))
		weapon.queue_free()
		weapon = null
		anim.weapon_prefix = ""
		equipment["weapon"] = null
	var item := ItemData.new()
	item.item_name = data.weapon_name
	item.item_type = ItemData.ItemType.WEAPON
	item.weapon_data = data
	item.icon = data.world_texture
	_equip_weapon(item)
	if saved_ammo >= 0 and weapon:
		weapon.current_ammo = saved_ammo
		weapon.can_shoot = saved_ammo > 0
		weapon.ammo_changed.emit(weapon.current_ammo, weapon.weapon_data.magazine_size)


func _drop_weapon(data: WeaponBase, pos: Vector2) -> void:
	var pickup_tscn: PackedScene = load("res://src/weapons/WorldWeapon.tscn")
	var pickup: Area2D = pickup_tscn.instantiate()
	pickup.weapon_resource = data
	pickup.saved_ammo = weapon.current_ammo if weapon else -1
	pickup.global_position = pos
	get_tree().current_scene.add_child(pickup)


func _equip_weapon(item: ItemData) -> void:
	var script_path: String = item.weapon_data.script_path if item.weapon_data else ""
	weapon = load(script_path if script_path else "res://src/weapons/Pistol.gd").new()
	if item.weapon_data:
		weapon.weapon_data = item.weapon_data
	else:
		weapon.weapon_data = load("res://resources/weapon_pistol.tres")
	add_child(weapon)
	weapon.position = Vector2.ZERO
	weapon.ammo_supplier = self
	weapon.ammo_changed.connect(_on_ammo_changed)
	weapon.reload_started.connect(_on_reload_started)
	weapon.reload_finished.connect(_on_reload_finished)
	weapon.shot_fired.connect(crosshair.add_spread)
	weapon.shot_fired.connect(gun_fx.show_tracer)
	weapon.shot_fired.connect(gun_fx.show_muzzle_flash)
	weapon.shot_fired.connect(_on_shot_shake)
	weapon.current_ammo = item.stored_ammo if item.stored_ammo >= 0 else 0
	equipment["weapon"] = item
	weapon.ammo_changed.emit(0, weapon.weapon_data.magazine_size)
	if weapon.weapon_data:
		anim.weapon_prefix = weapon.weapon_data.anim_prefix
	equipment_changed.emit("weapon")

func _take_ammo(count: int, ammo_item: ItemData = null) -> int:
	var remaining = count
	for i in range(backpack_size):
		if remaining <= 0:
			break
		var slot = backpack[i]
		if slot != null and slot.item is ItemData and slot.item.item_type == ItemData.ItemType.AMMO:
			if ammo_item and slot.item != ammo_item:
				continue
			var take = min(slot.quantity, remaining)
			_remove_item(i, take)
			remaining -= take
	return count - remaining


func _has_reserve_ammo(ammo_item: ItemData = null) -> bool:
	for i in range(backpack_size):
		var slot = backpack[i]
		if slot != null and slot.item is ItemData and slot.item.item_type == ItemData.ItemType.AMMO:
			if ammo_item and slot.item != ammo_item:
				continue
			return true
	return false


func _unequip(slot_type: String) -> void:
	if not equipment.has(slot_type):
		return
	var item: ItemData = equipment[slot_type] as ItemData
	if item == null:
		return
	match slot_type:
		"weapon":
			if weapon:
				if weapon.shot_fired.is_connected(crosshair.add_spread):
					weapon.shot_fired.disconnect(crosshair.add_spread)
				if weapon.shot_fired.is_connected(gun_fx.show_tracer):
					weapon.shot_fired.disconnect(gun_fx.show_tracer)
				if weapon.shot_fired.is_connected(gun_fx.show_muzzle_flash):
					weapon.shot_fired.disconnect(gun_fx.show_muzzle_flash)
				if weapon.shot_fired.is_connected(_on_shot_shake):
					weapon.shot_fired.disconnect(_on_shot_shake)
			item.stored_ammo = weapon.current_ammo
			weapon.queue_free()
			weapon = null
			anim.weapon_prefix = ""
			equipment[slot_type] = null
			equipment_changed.emit(slot_type)
			if _try_add_item(item, 1):
				return
			return
		"helmet":
			item.current_durability = head_armor_durability
			if _try_add_item(item, 1):
				equipment[slot_type] = null
				head_armor = 0
				head_armor_durability = 0
				equipment_changed.emit(slot_type)
		"vest":
			item.current_durability = body_armor_durability
			if _try_add_item(item, 1):
				equipment[slot_type] = null
				body_armor = 0
				body_armor_durability = 0
				equipment_changed.emit(slot_type)
		"throwable":
				if _try_add_item(item, 1):
					equipment[slot_type] = null
					current_throwable = null
					equipment_changed.emit(slot_type)


func _restore_enemies() -> void:
	GameState.apply_to_enemies()


func _on_shot_shake(_muzzle_pos: Vector2, _dir: Vector2) -> void:
	if weapon and weapon.weapon_data:
		$Camera2D.apply_shake(weapon.weapon_data.shake_intensity, weapon.weapon_data.shake_duration)
	else:
		$Camera2D.apply_shake(1.0, 0.05)


func _on_ammo_changed(_current: int, _max_ammo: int) -> void:
	pass

func _on_reload_started(reload_time: float) -> void:
	AudioManager.play("reload", global_position)
	anim.play_reload(anim.facing_vec())
	reload_duration = reload_time
	reload_elapsed = 0.0
	if reload_progress:
		reload_progress.value = 0.0
		reload_progress.visible = true

func _on_reload_finished() -> void:
	if reload_progress:
		reload_progress.value = 0.0
		reload_progress.visible = false
	reload_elapsed = 0.0
