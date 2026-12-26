class_name AStar
extends Node2D

const DIAGONAL_X_OFFSETS: Array[int] = [-1, 1]

@export
var tile_map: NavTileMap

var _astar: AStar2D = AStar2D.new()
var _tile_to_id: Dictionary[Vector2i, int] = {}
var _id_to_tile: Dictionary[int, Vector2i] = {}
var _nav_types: Dictionary[Vector2i, TilemapConstants.NavType] = {}
var _nav_bounds: Rect2i = Rect2i()


func _ready() -> void:
	rebuild_grid()


func rebuild_grid() -> void:
	_astar = AStar2D.new()
	_tile_to_id.clear()
	_id_to_tile.clear()
	_nav_types.clear()

	if tile_map == null:
		_nav_bounds = Rect2i()
		return

	_nav_bounds = tile_map.get_navigation_bounds()
	if _nav_bounds.size == Vector2i.ZERO:
		return

	_populate_navigable_points()
	_connect_navigable_edges()


func _populate_navigable_points() -> void:
	var next_id: int = 0
	for x: int in range(_nav_bounds.position.x, _nav_bounds.end.x):
		for y: int in range(_nav_bounds.position.y, _nav_bounds.end.y):
			var cell := Vector2i(x, y)
			var nav_type: TilemapConstants.NavType = _classify_tile(cell)
			if nav_type == TilemapConstants.NavType.IMPASSABLE:
				continue

			_astar.add_point(next_id, Vector2(cell))
			_tile_to_id[cell] = next_id
			_id_to_tile[next_id] = cell
			_nav_types[cell] = nav_type
			next_id += 1


func _connect_navigable_edges() -> void:
	for cell: Vector2i in _tile_to_id.keys():
		var id_a: int = _tile_to_id[cell]
		var type_a: TilemapConstants.NavType = _nav_types[cell]

		var right_cell: Vector2i = cell + Vector2i.RIGHT
		if _tile_to_id.has(right_cell):
			var type_right: TilemapConstants.NavType = _nav_types[right_cell]
			if type_a == TilemapConstants.NavType.PATH or type_right == TilemapConstants.NavType.PATH:
				_connect_bidirectional(id_a, _tile_to_id[right_cell])

		var down_cell: Vector2i = cell + Vector2i.DOWN
		if _tile_to_id.has(down_cell):
			_connect_bidirectional(id_a, _tile_to_id[down_cell])

		if not _is_solid(cell + Vector2i.UP):
			for dx: int in DIAGONAL_X_OFFSETS:
				var upper_cell := Vector2i(cell.x + dx, cell.y - 1)
				if _tile_to_id.has(upper_cell) and _nav_types[upper_cell] == TilemapConstants.NavType.PATH:
					_connect_bidirectional(id_a, _tile_to_id[upper_cell])


func get_nav_type(tile_cell: Vector2i) -> TilemapConstants.NavType:
	if _nav_types.has(tile_cell):
		return _nav_types[tile_cell]

	return TilemapConstants.NavType.IMPASSABLE


func has_nav_tile(tile_cell: Vector2i) -> bool:
	return _tile_to_id.has(tile_cell)


func resolve_target_tile(tile_cell: Vector2i) -> Vector2i:
	if has_nav_tile(tile_cell):
		return tile_cell

	var above_tile: Vector2i = tile_cell + Vector2i.UP
	if _is_solid(tile_cell) and get_nav_type(above_tile) == TilemapConstants.NavType.PATH:
		return above_tile

	return tile_cell


func is_in_bounds(global_point: Vector2) -> bool:
	var map_point: Vector2i = transform_global_to_map(global_point)
	return _nav_bounds.has_point(map_point)


func calculate_in_global(global_from: Vector2, global_to: Vector2) -> Array[Vector2]:
	var map_from: Vector2i = transform_global_to_map(global_from)
	var map_to: Vector2i = transform_global_to_map(global_to)

	var path: Array[Vector2i] = calculate_in_tiles(map_from, map_to)

	var global_path: Array[Vector2] = []

	for path_id: Vector2i in path:
		global_path.push_back(transform_map_to_global(path_id))

	return global_path


func calculate_in_tiles(tile_cell_from: Vector2i, tile_cell_to: Vector2i) -> Array[Vector2i]:
	if not _tile_to_id.has(tile_cell_from) or not _tile_to_id.has(tile_cell_to):
		return []

	var id_path: PackedInt64Array = _astar.get_id_path(_tile_to_id[tile_cell_from], _tile_to_id[tile_cell_to])
	var tile_path: Array[Vector2i] = []
	for point_id: int in id_path:
		tile_path.push_back(_id_to_tile[point_id])

	return tile_path


func transform_global_to_map(global_point: Vector2) -> Vector2i:
	var local_point: Vector2 = to_local(global_point)
	return tile_map.local_to_map(local_point)


func transform_map_to_global(tile_cell: Vector2i) -> Vector2:
	return to_global(tile_map.map_to_local(tile_cell))


func _classify_tile(tile_cell: Vector2i) -> TilemapConstants.NavType:
	if _is_solid(tile_cell):
		return TilemapConstants.NavType.IMPASSABLE

	if _is_solid(tile_cell + Vector2i.DOWN):
		return TilemapConstants.NavType.PATH

	if _is_climbable_terrain(tile_cell + Vector2i.LEFT) or _is_climbable_terrain(tile_cell + Vector2i.RIGHT):
		return TilemapConstants.NavType.CLIMB

	return TilemapConstants.NavType.IMPASSABLE


func _is_solid(tile_cell: Vector2i) -> bool:
	return tile_map != null and tile_map.get_cell_tile_data(tile_cell) != null


func _is_climbable_terrain(tile_cell: Vector2i) -> bool:
	if tile_map == null or tile_map.tile_set == null:
		return false

	if tile_map.tile_set.get_custom_data_layer_by_name(TilemapConstants.CLIMBABLE_KEY) < 0:
		return false

	var cell_tile_data: TileData = tile_map.get_cell_tile_data(tile_cell)
	if cell_tile_data == null:
		return false

	var climbable_value: Variant = cell_tile_data.get_custom_data(TilemapConstants.CLIMBABLE_KEY)
	return climbable_value is bool and (climbable_value as bool)


func _connect_bidirectional(id_a: int, id_b: int) -> void:
	if not _astar.are_points_connected(id_a, id_b):
		_astar.connect_points(id_a, id_b, true)
