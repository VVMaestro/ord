class_name StateStep
extends RefCounted

var state_type: StatesConstants.State
var target_tile: Vector2i
var context: Dictionary

func _init(
	type: StatesConstants.State,
	tile: Vector2i = Vector2i.ZERO,
	extra_context: Dictionary = {}
) -> void:
	state_type = type
	target_tile = tile
	context = extra_context
