class_name StateQueue
extends RefCounted

var queue: Array[StateStep] = []

func _init(initial_steps: Array[StateStep] = []) -> void:
	push_all(initial_steps)

func push(step: StateStep) -> void:
	queue.push_back(step)

func push_all(steps: Array[StateStep]) -> void:
	for step: StateStep in steps:
		queue.push_back(step)

func pop() -> StateStep:
	if queue.is_empty():
		return null
	return queue.pop_front()

func first() -> StateStep:
	if queue.is_empty():
		return null
	return queue[0]

func clear() -> void:
	queue.clear()

func size() -> int:
	return queue.size()

func is_empty() -> bool:
	return queue.is_empty()
