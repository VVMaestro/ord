class_name StateMachine
extends RefCounted

signal chain_started
signal chain_finished

var state_core_entity: StateCoreEntity
var state_factory: StateFactory
var state_queue: StateQueue
var current_state: State
var _is_running_chain: bool = false

func _init(core_entity: StateCoreEntity, states: Array[Script]) -> void:
	state_core_entity = core_entity
	state_factory = StateFactory.new(states)
	state_queue = StateQueue.new()
	_activate_step(StateStep.new(StatesConstants.State.IDLE))

func do(delta: float) -> void:
	if current_state != null:
		current_state.do(delta)

func is_state(state_type: StatesConstants.State) -> bool:
	return current_state != null and current_state.get_state_name() == state_type

func run_chain(steps: Array[StateStep]) -> bool:
	if _is_running_chain or not is_state(StatesConstants.State.IDLE) or steps.is_empty():
		return false

	state_queue.clear()
	state_queue.push_all(steps)
	_is_running_chain = true
	chain_started.emit()
	next_state()
	return true

func next_state() -> void:
	if state_queue.is_empty():
		_activate_step(StateStep.new(StatesConstants.State.IDLE))
		if _is_running_chain:
			_is_running_chain = false
			chain_finished.emit()
		return

	var next_step: StateStep = state_queue.pop()
	_activate_step(next_step)

func _activate_step(step: StateStep) -> void:
	if current_state != null:
		if current_state.state_ended.is_connected(_on_current_state_ended):
			current_state.state_ended.disconnect(_on_current_state_ended)
		current_state.exit()

	current_state = state_factory.create_state(step, state_core_entity)
	current_state.state_ended.connect(_on_current_state_ended)
	current_state.enter()

func _on_current_state_ended() -> void:
	next_state()
