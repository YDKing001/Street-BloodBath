# LootManager.gd — 战利品数据管理 Autoload
extends Node

var _player_items: Array = []
var _loot_items: Array = []

signal loot_panel_toggled(player_inventory: Array, loot_inventory: Array)
signal item_transferred(item_data: Dictionary, from_loot_to_player: bool)

func open_loot_panel(player_items: Array, loot_items: Array) -> void:
	_player_items = player_items
	_loot_items = loot_items
	loot_panel_toggled.emit(_player_items, _loot_items)

func transfer_item(item_data: Dictionary, from_loot_to_player: bool) -> void:
	if from_loot_to_player:
		_loot_items.erase(item_data)
		item_transferred.emit(item_data, true)
	else:
		_player_items.erase(item_data)
		item_transferred.emit(item_data, false)
