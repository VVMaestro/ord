class_name MoveState
extends State

var target_pos: Vector2

func enter() -> void:
	super.enter()
	target_pos = entity.a_star_grid.transform_map_to_global(step.target_tile)

func do(delta: float) -> void:
	var next_pos: Vector2 = entity.position.move_toward(target_pos, delta * entity.move_speed)

	if next_pos.x < entity.position.x:
		entity.turn_left()
	elif next_pos.x > entity.position.x:
		entity.turn_right()

	entity.position = next_pos

	if entity.position == target_pos:
		state_ended.emit()
