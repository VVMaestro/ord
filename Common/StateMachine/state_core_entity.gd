class_name StateCoreEntity
extends CharacterBody2D

var animation_player: AnimationPlayer
var sprite: Sprite2D
var state_machine: StateMachine
var action_planner: ActionPlanner

@export
var a_star_grid: AStar

@export
var move_speed: int = 40

func _ready() -> void:
	animation_player = $AnimationPlayer
	sprite = $Sprite2D
	action_planner = ActionPlanner.new(a_star_grid)
	state_machine = StateMachine.new(self, get_states())
	state_machine.chain_started.connect(_on_chain_started)
	state_machine.chain_finished.connect(_on_chain_finished)

func get_states() -> Array[Script]:
	return []

func is_state(state: StatesConstants.State) -> bool:
	return state_machine != null and state_machine.is_state(state)

func turn_left() -> void:
	sprite.flip_h = true

func turn_right() -> void:
	sprite.flip_h = false

func get_entity_tile() -> Vector2i:
	return a_star_grid.transform_global_to_map(position)

func plan_move_to(target_tile: Vector2i) -> Array[StateStep]:
	if not is_state(StatesConstants.State.IDLE):
		return []

	return action_planner.plan_move(get_entity_tile(), target_tile)

func build_preview_points(steps: Array[StateStep]) -> Array[Vector2]:
	if steps.is_empty():
		return []

	var points: Array[Vector2] = [a_star_grid.transform_map_to_global(get_entity_tile())]
	for step: StateStep in steps:
		points.push_back(a_star_grid.transform_map_to_global(step.target_tile))

	return points

func command_move_to(target_tile: Vector2i) -> bool:
	var steps: Array[StateStep] = plan_move_to(target_tile)
	if steps.is_empty():
		return false

	return state_machine.run_chain(steps)

func _on_chain_started() -> void:
	EventBus.emit_actor_chain_started(self)

func _on_chain_finished() -> void:
	EventBus.emit_actor_chain_finished(self)
