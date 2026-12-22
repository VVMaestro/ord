class_name MoController
extends StateCoreEntity

func _ready() -> void:
	super()

func _process(delta: float) -> void:
	state_machine.do(delta)

func get_states() -> Array[Script]:
	return [
		IdleState,
		RunState,
		ClimbState,
	]
