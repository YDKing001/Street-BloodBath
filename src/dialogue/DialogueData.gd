# src/dialogue/DialogueData.gd
extends Resource
class_name DialogueData

@export var speaker_name: String = ""
@export var text: String = ""
@export var choices: Array[Dictionary] = []
@export var next_id: int = -1
@export var portrait: Texture2D
@export var quest_flag_set: String = ""
