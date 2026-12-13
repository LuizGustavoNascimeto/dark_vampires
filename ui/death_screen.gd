extends Control

@onready var revive_button: Button = $Panel/Margin/Revive/Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	revive_button.pressed.connect(_on_revive)

func open() -> void:
	visible = true
	get_tree().paused = true
	revive_button.grab_focus()

func _on_revive() -> void:
	visible = false
	var player := get_tree().get_first_node_in_group("player")
	if player != null:
		Checkpoint.respawn_world(player)
	get_tree().paused = false
