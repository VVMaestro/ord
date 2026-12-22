class_name StateCoreEntity
extends CharacterBody2D

signal chain_started
signal chain_finished

var animation_player: AnimationPlayer
var sprite: Sprite2D
var state_machine: StateMachine
var action_planner: ActionPlanner

@export
var a_star_grid: AStar

@export
var move_speed: int = 40

@export
var tile_map: NavTileMap

func _ready() -> void:
	animation_player = $AnimationPlayer
	sprite = $Sprite2D
	action_planner = ActionPlanner.new(a_star_grid)
	state_machine = StateMachine.new(self, get_states())
	state_machine.chain_started.connect(_on_chain_started)
	state_machine.chain_finished.connect(_on_chain_finished)

	if tile_map != null:
		tile_map.clicked_tile.connect(_on_tile_clicked)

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

func command_move_to(target_tile: Vector2i) -> bool:
	if not is_state(StatesConstants.State.IDLE):
		return false

	var steps: Array[StateStep] = action_planner.plan_move(get_entity_tile(), target_tile)
	if steps.is_empty():
		return false

	return state_machine.run_chain(steps)

func _on_tile_clicked(target_tile: Vector2i) -> void:
	command_move_to(target_tile)

func _on_chain_started() -> void:
	chain_started.emit()

func _on_chain_finished() -> void:
	chain_finished.emit()
