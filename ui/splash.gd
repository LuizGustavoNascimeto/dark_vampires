extends Control

@export var duration := 2.5

func _ready() -> void:
	await get_tree().create_timer(duration).timeout
	get_tree().change_scene_to_file("res://ui/menu.tscn")
