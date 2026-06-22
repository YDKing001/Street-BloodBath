# src/inventory/ItemData.gd
extends Resource
class_name ItemData

enum ItemType {
	WEAPON = 0,
	AMMO = 1,
	CONSUMABLE = 2,
	KEY_ITEM = 3,
	ARMOR = 4,
	THROWABLE = 5
}

@export var item_name: String = ""
@export var icon: Texture2D
@export var item_type: ItemType = ItemType.CONSUMABLE
@export var description: String = ""
@export var stackable: bool = false
@export var max_stack: int = 99
@export var heal_amount: int = 0
@export var restore_ammo: int = 0
@export var armor_value: int = 0
@export var durability: int = 0
@export var stored_ammo: int = -1
@export var current_durability: int = -1
# 药品/消耗品新增字段
@export var max_durability: int = -1
@export var use_time: float = 0.0
@export var instant_use: bool = false
@export var removes_bleeding: bool = false
@export var removes_pain: bool = false
@export var removes_fracture: bool = false
@export var removes_all: bool = false

@export var rarity_color: Color = Color.GRAY
@export var throwable_scene: PackedScene
@export var weapon_data: WeaponBase
