class_name RunState
extends MoveState

func get_state_name() -> StatesConstants.State:
	return StatesConstants.State.RUN

static func get_static_state_name() -> StatesConstants.State:
	return StatesConstants.State.RUN

func enter() -> void:
	super.enter()
	play_animation(StatesConstants.ANIM["RUN"])
