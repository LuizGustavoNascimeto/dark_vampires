extends Control

@onready var play: Button = $Container/HBoxContainer/VBoxContainer/Play
@onready var quit: Button = $Container/HBoxContainer/VBoxContainer/Quit
@onready var buttons: HBoxContainer = $Container/HBoxContainer
@onready var loading: Label = %Loading

func _ready() -> void:
	play.pressed.connect(_on_play)
	quit.pressed.connect(_on_quit)
	play.grab_focus()

func _on_play() -> void:
	play.disabled = true
	quit.disabled = true
	buttons.hide()
	loading.show()
	loading.move_to_front()
	await RenderingServer.frame_post_draw
	get_tree().change_scene_to_file("res://test_level.tscn")

func _on_quit() -> void:
	get_tree().quit()
