class_name StateFactory
extends RefCounted

var states_dict: Dictionary[StatesConstants.State, Script] = {}

func _init(initial_states: Array[Script]) -> void:
	for initial_state: Script in initial_states:
		var state_name: StatesConstants.State = initial_state.call("get_static_state_name")
		states_dict[state_name] = initial_state

func get_state(state_name: StatesConstants.State) -> Script:
	assert(states_dict.has(state_name), "No state %s in state factory" % state_name)
	return states_dict.get(state_name)

func create_state(step: StateStep, entity: StateCoreEntity) -> State:
	var state_script: GDScript = get_state(step.state_type) as GDScript
	assert(state_script != null, "State script for %s is not a GDScript" % step.state_type)
	return state_script.new(entity, step) as State
