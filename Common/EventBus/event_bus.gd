extends Node

#region Map
signal map_entered
signal map_exited
signal tile_hovered(tile: Vector2i)
signal tile_clicked(tile: Vector2i)
#endregion

#region Actor
signal active_actor_changed(actor: StateCoreEntity)
signal actor_chain_started(actor: StateCoreEntity)
signal actor_chain_finished(actor: StateCoreEntity)
#endregion

#region Preview
signal preview_path_changed(points: Array[Vector2], steps: Array[StateStep])
#endregion


#region Map Emitters
func emit_map_entered() -> void:
	map_entered.emit()


func emit_map_exited() -> void:
	map_exited.emit()


func emit_tile_hovered(tile: Vector2i) -> void:
	tile_hovered.emit(tile)


func emit_tile_clicked(tile: Vector2i) -> void:
	tile_clicked.emit(tile)
#endregion


#region Actor Emitters
func emit_active_actor_changed(actor: StateCoreEntity) -> void:
	active_actor_changed.emit(actor)


func emit_actor_chain_started(actor: StateCoreEntity) -> void:
	actor_chain_started.emit(actor)


func emit_actor_chain_finished(actor: StateCoreEntity) -> void:
	actor_chain_finished.emit(actor)
#endregion


#region Preview Emitters
func emit_preview_path_changed(points: Array[Vector2], steps: Array[StateStep]) -> void:
	preview_path_changed.emit(points, steps)
#endregion
