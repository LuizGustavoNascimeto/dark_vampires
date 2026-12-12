extends Control

@onready var play: Button = $Container/HBoxContainer/VBoxContainer/Play
@onready var credits_button: Button = $Container/HBoxContainer/VBoxContainer/CreditsButton
@onready var quit: Button = $Container/HBoxContainer/VBoxContainer/Quit
@onready var menu: VBoxContainer = $Container
@onready var buttons: HBoxContainer = $Container/HBoxContainer
@onready var credits: VBoxContainer = $Credits
@onready var back: Button = $Credits/Back
@onready var loading: Label = %Loading

func _ready() -> void:
	play.pressed.connect(_on_play)
	credits_button.pressed.connect(_show_credits)
	back.pressed.connect(_hide_credits)
	quit.pressed.connect(_on_quit)
	play.grab_focus()

func _show_credits() -> void:
	menu.hide()
	credits.show()
	back.grab_focus()

func _hide_credits() -> void:
	credits.hide()
	menu.show()
	play.grab_focus()

func _on_play() -> void:
	play.disabled = true
	credits_button.disabled = true
	quit.disabled = true
	buttons.hide()
	loading.show()
	loading.move_to_front()
	await RenderingServer.frame_post_draw
	get_tree().change_scene_to_file("res://main.tscn")

func _on_quit() -> void:
	get_tree().quit()
