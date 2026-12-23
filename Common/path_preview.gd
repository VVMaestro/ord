class_name PathPreview
extends Line2D


func _init() -> void:
	width = 2.0


func _ready() -> void:
	EventBus.preview_path_changed.connect(_on_preview_path_changed)


func _exit_tree() -> void:
	if EventBus.preview_path_changed.is_connected(_on_preview_path_changed):
		EventBus.preview_path_changed.disconnect(_on_preview_path_changed)


func _on_preview_path_changed(points: Array[Vector2], _steps: Array[StateStep]) -> void:
	clear_points()
	for point: Vector2 in points:
		add_point(to_local(point))
