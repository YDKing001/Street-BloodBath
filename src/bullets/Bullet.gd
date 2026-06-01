# src/bullets/Bullet.gd
extends Area2D

var speed: float = 1500.0
var direction: Vector2 = Vector2.RIGHT
var damage: int = 1
var shooter_faction: String = ""
var shooter: Node2D
var knockback: float = 5.0

var _trail_points: Array[Vector2] = []
var _bounced: bool = false
const TRAIL_LENGTH: int = 12
const TRAIL_COLOR: Color = Color(0.98, 0.85, 0.2, 0.9)
const RICOCHET_SPREAD: float = 0.4

@onready var timer: Timer = $Timer

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	timer.timeout.connect(queue_free)
	timer.start(3.0)

func _physics_process(delta: float) -> void:
	_trail_points.push_front(global_position)
	if _trail_points.size() > TRAIL_LENGTH:
		_trail_points.resize(TRAIL_LENGTH)

	position += direction * speed * delta
	queue_redraw()

func _draw() -> void:
	if _trail_points.size() < 2:
		return

	var local_pts: Array[Vector2] = []
	for pt in _trail_points:
		local_pts.append(to_local(pt))

	for i in range(local_pts.size() - 1):
		var alpha: float = 1.0 - float(i) / TRAIL_LENGTH
		var width: float = 3.0 * alpha
		draw_line(local_pts[i], local_pts[i + 1], Color(TRAIL_COLOR, TRAIL_COLOR.a * alpha), width)

func _hit_character(body: Node2D, dmg: int) -> bool:
	if body.get("collision_layer") == 0:
		return false
	if body.get("faction") != shooter_faction:
		var atk_pos: Vector2 = shooter.global_position if shooter else global_position
		body.take_damage(dmg, atk_pos, knockback)
		return true
	return false

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("boundary"):
		queue_free()
		return
	if body.is_in_group("cover"):
		_try_ricochet()
		return
	if body.get_node_or_null("HurtBox") != null:
		return
	if body.has_method("take_damage"):
		if _hit_character(body, damage):
			queue_free()
		return
	_try_ricochet()

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("cover_hitbox"):
		_try_ricochet()
		return
	var parent = area.get_parent()
	if parent and parent.has_method("take_damage"):
		var dmg = damage * 2 if area.name == "HeadBox" else damage
		if _hit_character(parent, dmg):
			queue_free()

func _try_ricochet() -> void:
	if _bounced:
		queue_free()
		return
	_bounced = true
	if shooter and shooter.has_method("_on_shot_missed"):
		shooter._on_shot_missed()
	_spawn_spark(global_position)
	direction = -direction.rotated(randf_range(-RICOCHET_SPREAD, RICOCHET_SPREAD))
	# 弹头挪回反弹点，避免卡墙里
	position -= direction * 4
	_trail_points.clear()

func _spawn_spark(pos: Vector2) -> void:
	for i in range(5):
		var dot = Sprite2D.new()
		dot.texture = _make_dot_tex()
		dot.global_position = pos + Vector2(randf_range(-4, 4), randf_range(-4, 4))
		dot.z_index = 11
		get_tree().current_scene.add_child(dot)
		var tween = dot.create_tween()
		var angle = randf_range(0, TAU)
		var dist = randf_range(10, 25)
		tween.tween_property(dot, "position", dot.position + Vector2(cos(angle), sin(angle)) * dist, 0.2)
		tween.parallel().tween_property(dot, "modulate:a", 0.0, 0.2)
		tween.tween_callback(dot.queue_free)

var _dot_tex: ImageTexture

func _make_dot_tex() -> ImageTexture:
	if _dot_tex:
		return _dot_tex
	var img = Image.create(3, 3, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 0.85, 0.2, 1))
	_dot_tex = ImageTexture.create_from_image(img)
	return _dot_tex
