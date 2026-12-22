class_name ActionPlanner
extends RefCounted

var a_star_grid: AStar

func _init(grid: AStar) -> void:
	a_star_grid = grid

func plan_move(from_tile: Vector2i, target_tile: Vector2i) -> Array[StateStep]:
	if from_tile == target_tile:
		return []

	var full_path: Array[Vector2i] = a_star_grid.calculate_in_tiles(from_tile, target_tile)
	if full_path.size() <= 1:
		return []

	var steps: Array[StateStep] = []
	for i: int in range(1, full_path.size()):
		var step: StateStep = _resolve_tile_step(full_path[i])
		if step == null:
			return []
		steps.push_back(step)

	return steps

func _resolve_tile_step(tile: Vector2i) -> StateStep:
	var tile_type: TilemapConstants.TileType = a_star_grid.get_tile_type(tile)
	match tile_type:
		TilemapConstants.TileType.PATH:
			return StateStep.new(StatesConstants.State.RUN, tile)
		TilemapConstants.TileType.CLIMB:
			return StateStep.new(StatesConstants.State.CLIMB, tile)
		_:
			return null
