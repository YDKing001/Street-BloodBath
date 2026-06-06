# src/effects/BloodParticles.gd — 血粒子一次性爆发
extends GPUParticles2D

# 粒子数量
@export var bp_count: int = 40
# 粒子寿命（秒）
@export var bp_lifetime: float = 0.5
# 粒子最小缩放（粒子死亡时缩到多小）
@export var bp_scale_min: float = 1.0
# 粒子最大缩放（粒子出生时多大）
@export var bp_scale_max: float = 3.0
# 最小速度
@export var bp_speed_min: float = 150.0
# 最大速度
@export var bp_speed_max: float = 350.0
# 扩散角度（180 = 全方向）
@export var bp_spread: float = 180.0
# 重力
@export var bp_gravity: float = 400.0
# 粒子颜色
@export var bp_color: Color = Color(0.6, 0.02, 0.02, 1)


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	emitting = false
	# 确保 process_material 不为空，避免渲染器报 uniform_set is null
	var default_mat := ParticleProcessMaterial.new()
	default_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_POINT
	process_material = default_mat


func spray(dir: Vector2) -> void:
	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_POINT
	mat.direction = Vector3(0, -1, 0)
	mat.spread = bp_spread
	mat.initial_velocity_min = bp_speed_min
	mat.initial_velocity_max = bp_speed_max
	mat.gravity = Vector3(0, bp_gravity, 0)
	mat.scale_min = bp_scale_min
	mat.scale_max = bp_scale_max
	mat.color = bp_color
	mat.lifetime_randomness = 0.3
	process_material = mat

	amount = bp_count
	lifetime = bp_lifetime
	one_shot = true
	explosiveness = 1.0
	global_rotation = dir.angle()
	restart()
