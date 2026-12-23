extends Node2D

@export
var initial_actor: StateCoreEntity


func _ready() -> void:
	if initial_actor != null:
		EventBus.emit_active_actor_changed(initial_actor)
