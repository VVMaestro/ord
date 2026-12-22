class_name ClimbState
extends MoveState

func get_state_name() -> StatesConstants.State:
	return StatesConstants.State.CLIMB

static func get_static_state_name() -> StatesConstants.State:
	return StatesConstants.State.CLIMB

func enter() -> void:
	super.enter()
	play_animation(StatesConstants.ANIM["CLIMB"])
