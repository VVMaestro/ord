class_name PlayerController
extends Node

var active_actor: StateCoreEntity = null
var _is_on_map: bool = false
var _hovered_tile: Vector2i = Vector2i(-1, -1)


func _ready() -> void:
	EventBus.active_actor_changed.connect(_on_active_actor_changed)
	EventBus.map_entered.connect(_on_map_entered)
	EventBus.map_exited.connect(_on_map_exited)
	EventBus.tile_hovered.connect(_on_tile_hovered)
	EventBus.tile_clicked.connect(_on_tile_clicked)
	EventBus.actor_chain_started.connect(_on_actor_chain_started)
	EventBus.actor_chain_finished.connect(_on_actor_chain_finished)


func _exit_tree() -> void:
	if EventBus.active_actor_changed.is_connected(_on_active_actor_changed):
		EventBus.active_actor_changed.disconnect(_on_active_actor_changed)
	if EventBus.map_entered.is_connected(_on_map_entered):
		EventBus.map_entered.disconnect(_on_map_entered)
	if EventBus.map_exited.is_connected(_on_map_exited):
		EventBus.map_exited.disconnect(_on_map_exited)
	if EventBus.tile_hovered.is_connected(_on_tile_hovered):
		EventBus.tile_hovered.disconnect(_on_tile_hovered)
	if EventBus.tile_clicked.is_connected(_on_tile_clicked):
		EventBus.tile_clicked.disconnect(_on_tile_clicked)
	if EventBus.actor_chain_started.is_connected(_on_actor_chain_started):
		EventBus.actor_chain_started.disconnect(_on_actor_chain_started)
	if EventBus.actor_chain_finished.is_connected(_on_actor_chain_finished):
		EventBus.actor_chain_finished.disconnect(_on_actor_chain_finished)


func _has_valid_active_actor() -> bool:
	return active_actor != null and is_instance_valid(active_actor)


func _clear_preview() -> void:
	var empty_points: Array[Vector2] = []
	var empty_steps: Array[StateStep] = []
	EventBus.emit_preview_path_changed(empty_points, empty_steps)


func _update_preview() -> void:
	if not _is_on_map or not _has_valid_active_actor() or not active_actor.is_state(StatesConstants.State.IDLE):
		_clear_preview()
		return

	var steps: Array[StateStep] = active_actor.plan_move_to(_hovered_tile)
	if steps.is_empty():
		_clear_preview()
		return

	var points: Array[Vector2] = active_actor.build_preview_points(steps)
	EventBus.emit_preview_path_changed(points, steps)


func _on_active_actor_changed(actor: StateCoreEntity) -> void:
	active_actor = actor
	_update_preview()


func _on_map_entered() -> void:
	_is_on_map = true


func _on_map_exited() -> void:
	_is_on_map = false
	_hovered_tile = Vector2i(-1, -1)
	_clear_preview()


func _on_tile_hovered(tile: Vector2i) -> void:
	_is_on_map = true
	_hovered_tile = tile
	_update_preview()


func _on_tile_clicked(tile: Vector2i) -> void:
	if _has_valid_active_actor():
		active_actor.command_move_to(tile)


func _on_actor_chain_started(actor: StateCoreEntity) -> void:
	if _has_valid_active_actor() and actor == active_actor:
		_clear_preview()


func _on_actor_chain_finished(actor: StateCoreEntity) -> void:
	if _has_valid_active_actor() and actor == active_actor:
		_update_preview()
