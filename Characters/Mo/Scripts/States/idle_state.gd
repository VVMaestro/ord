class_name IdleState
extends State

func get_state_name() -> StatesConstants.State:
	return StatesConstants.State.IDLE

static func get_static_state_name() -> StatesConstants.State:
	return StatesConstants.State.IDLE

func enter() -> void:
	super.enter()
	play_animation(StatesConstants.ANIM["IDLE"])
