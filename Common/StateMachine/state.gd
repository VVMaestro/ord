class_name State
extends RefCounted

signal state_ended

var entity: StateCoreEntity
var step: StateStep

func _init(core_entity: StateCoreEntity, state_step: StateStep = null) -> void:
	entity = core_entity
	step = state_step

func enter() -> void:
	pass

func exit() -> void:
	pass

func do(_delta: float) -> void:
	pass

func play_animation(anim_name: String) -> void:
	var anim_player: AnimationPlayer = entity.animation_player
	if anim_player.current_animation == anim_name and anim_player.is_playing():
		return
	anim_player.play(anim_name)

func get_state_name() -> StatesConstants.State:
	return StatesConstants.State.BASE

static func get_static_state_name() -> StatesConstants.State:
	return StatesConstants.State.BASE
