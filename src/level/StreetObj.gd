# src/level/StreetObj.gd — 场景物件（金属/非金属材质区分）
extends StaticBody2D

@export var material_type: String = "NM"
@export var hp: int = 100
@export var damage_per_hit: int = 20

var _player_near: bool = false
var _player: Node2D
var is_looted: bool = false
var _e_label: Label

const WATER_BOTTLE: String = "res://resources/items/water_bottle.tres"
const DEBRIS_TEX: String = "res://assets/sprites/debris_particle.png"
const POPUP_SCENE: String = "res://src/ui/ItemPickupPopup.tscn"
const BOTTLE_ICON: String = "res://assets/sprites/waterBottle.png"


func _ready() -> void:
	if material_type == "M":
		$InteractArea.monitoring = true
		_setup_e_label()
	else:
		$InteractArea.monitoring = false

	$HitArea.area_entered.connect(_on_hit)
	$InteractArea.body_entered.connect(_on_player_enter)
	$InteractArea.body_exited.connect(_on_player_exit)
	print("[StreetObj] ready ", name, " material=", material_type, " hp=", hp)


func _setup_e_label() -> void:
	_e_label = Label.new()
	_e_label.text = "E"
	_e_label.add_theme_color_override("font_color", Color.WHITE)
	_e_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_e_label.visible = false
	_e_label.position = Vector2(-10, -$Sprite2D.texture.get_height() / 2.0 - 20)
	add_child(_e_label)


func _process(_delta: float) -> void:
	if material_type == "M" and _player_near and not is_looted:
		if Input.is_action_just_pressed("interact"):
			_loot_water()


# ========== 受击 ==========

func _on_hit(area: Area2D) -> void:
	if not area.get("damage"):
		return

	print("[StreetObj] 物件受击, material=", material_type, " HP=", hp)

	if material_type == "M":
		AudioManager.play("hit_metal", global_position)
		_spawn_sparks(area.global_position, Color(1, 0.85, 0.2, 1))
	else:
		AudioManager.play("hit_rock", global_position)
		_spawn_sparks(area.global_position, Color(1, 0.95, 0.7, 1))
		hp -= damage_per_hit
		if hp <= 0:
			_destroy()


func _spawn_sparks(hit_pos: Vector2, spark_color: Color) -> void:
	var p := GPUParticles2D.new()
	p.amount = 6
	p.lifetime = 0.15
	p.one_shot = true
	p.explosiveness = 1.0
	p.global_position = hit_pos
	p.z_index = 20
	var tex: Texture2D = load("res://assets/sprites/hitSpark.png")
	if tex:
		p.texture = tex

	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	mat.emission_sphere_radius = 4.0
	mat.initial_velocity_min = 60.0
	mat.initial_velocity_max = 140.0
	mat.direction = Vector3(0, -1, 0)
	mat.spread = 60.0
	mat.gravity = Vector3(0, 200, 0)
	mat.color = spark_color
	p.process_material = mat

	get_tree().current_scene.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


func _destroy() -> void:
	print("[StreetObj] NM物件摧毁，生成碎片粒子")

	var tw := create_tween()
	tw.tween_property($Sprite2D, "modulate", Color.WHITE, 0.1)
	tw.tween_callback(_spawn_destroy_debris)
	tw.tween_callback(queue_free)

	$BaseCollision.set_deferred("disabled", true)
	$MidBody/MidCollision.set_deferred("disabled", true)
	$OcclusionZone/CollisionShape2D.set_deferred("disabled", true)
	$HitArea/CollisionShape2D.set_deferred("disabled", true)
	$InteractArea.set_deferred("monitoring", false)


func _spawn_destroy_debris() -> void:
	var p := GPUParticles2D.new()
	p.amount = randi_range(15, 20)
	p.lifetime = randf_range(0.3, 0.5)
	p.one_shot = true
	p.explosiveness = 1.0
	p.global_position = global_position
	p.z_index = 20

	var tex: Texture2D
	if ResourceLoader.exists(DEBRIS_TEX):
		tex = load(DEBRIS_TEX)
	if not tex:
		var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
		img.fill(Color(1, 1, 1, 1))
		tex = ImageTexture.create_from_image(img)
	p.texture = tex

	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	mat.emission_sphere_radius = 8.0
	mat.initial_velocity_min = 200.0
	mat.initial_velocity_max = 400.0
	mat.spread = 180.0
	mat.gravity = Vector3(0, 600, 0)
	mat.scale_min = 0.8
	mat.scale_max = 1.2
	mat.color = Color(1, 1, 1, 1)
	p.process_material = mat

	get_tree().current_scene.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


# ========== 交互 ==========

func _on_player_enter(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_near = true
		_player = body
		if material_type == "M" and not is_looted and _e_label:
			_e_label.visible = true


func _on_player_exit(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_near = false
		_player = null
		if _e_label:
			_e_label.visible = false


func _loot_water() -> void:
	if is_looted or not _player:
		return

	var item: ItemData = load(WATER_BOTTLE)
	if not item:
		print("Error: water_bottle item data not found at ", WATER_BOTTLE)
		return

	var count: int = int(randf_range(1, 4))
	var given: int = 0
	for _i in range(count):
		if _player.has_method("_try_add_item") and _player._try_add_item(item, 1):
			given += 1
		else:
			break

	if given == 0:
		_show_popup("Backpack Full")
		return

	print("[StreetObj] 获得 ", given, " 个空水瓶")
	is_looted = true
	_e_label.visible = false
	_e_label.queue_free()
	_e_label = null

	var tw := create_tween()
	tw.tween_property($Sprite2D, "modulate:a", 0.4, 0.3)

	_show_popup("空水瓶 X" + str(given))

	var sfx := AudioManager.get_node_or_null("pickup")
	if sfx:
		var ap := AudioStreamPlayer2D.new()
		ap.stream = sfx.stream if sfx is AudioStreamPlayer2D else null
		if ap.stream:
			ap.pitch_scale = randf_range(0.9, 1.1)
			ap.global_position = global_position
			get_tree().current_scene.add_child(ap)
			ap.play()
			ap.finished.connect(ap.queue_free)


func _show_popup(text: String) -> void:
	print("[StreetObj] 弹窗显示: ", text)

	var popup_scene: PackedScene = load(POPUP_SCENE)
	var popup: Control = popup_scene.instantiate()
	var hud: CanvasLayer = get_tree().get_first_node_in_group("hud")
	if hud:
		hud.add_child(popup)
	else:
		get_tree().current_scene.add_child(popup)

	var tex: Texture2D = load(BOTTLE_ICON)
	popup.setup(tex, text, 0)
