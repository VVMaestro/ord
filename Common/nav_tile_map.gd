class_name NavTileMap
extends TileMapLayer

var is_on_map: bool = false

var last_tile_index: Vector2i = Vector2i(-1, -1)

var input_event_processor: InputEventProcessor

func _ready() -> void:
	input_event_processor = InputEventProcessor.new()
	input_event_processor.add_strategy(InputEventMouseMotion.new(), process_mouse_motion_event)
	input_event_processor.add_strategy(InputEventMouseButton.new(), process_mouse_button_event)

func _input(event: InputEvent) -> void:
	input_event_processor.process(event)

func process_mouse_motion_event(_input_event: InputEventMouseMotion) -> void:
	var tile_index: Vector2i = get_tile_index()

	if not is_on_map and is_tile():
		is_on_map = true
		EventBus.emit_map_entered()

	if is_tile() and tile_index != last_tile_index:
		last_tile_index = tile_index
		EventBus.emit_tile_hovered(tile_index)

	if is_on_map and not is_tile():
		is_on_map = false
		last_tile_index = Vector2i(-1, -1)
		EventBus.emit_map_exited()

func process_mouse_button_event(input_event: InputEventMouseButton) -> void:
	if input_event.button_index == MOUSE_BUTTON_LEFT and input_event.pressed and is_tile():
		EventBus.emit_tile_clicked(get_tile_index())

func is_tile() -> bool:
	return get_navigation_bounds().has_point(get_tile_index())

func get_navigation_bounds() -> Rect2i:
	var used_rect: Rect2i = get_used_rect()
	if used_rect.size == Vector2i.ZERO:
		return Rect2i()

	return used_rect.grow(1)

func get_tile_index() -> Vector2i:
	var point: Vector2 = get_local_mouse_position()

	return local_to_map(point)
