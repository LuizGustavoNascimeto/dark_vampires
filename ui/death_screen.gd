extends Control

const KEY_E := preload("res://ui/teclas/tecla-e.png")
const KEY_A := preload("res://ui/teclas/tecla-a.png")

@onready var revive_button: Button = $Panel/Margin/Revive/Row/Button
@onready var pad_button: TextureRect = $Panel/Margin/Revive/Row/PadButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	revive_button.pressed.connect(_on_revive)

func open() -> void:
	visible = true
	_apply_key_icon(not Input.get_connected_joypads().is_empty())
	get_tree().paused = true
	revive_button.grab_focus.call_deferred()

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and abs(event.axis_value) >= 0.4):
		_apply_key_icon(true)
	elif event is InputEventKey or event is InputEventMouseButton:
		_apply_key_icon(false)
	if event.is_action_pressed("interact"):
		_on_revive()
		get_viewport().set_input_as_handled()

func _apply_key_icon(pad: bool) -> void:
	pad_button.texture = KEY_A if pad else KEY_E
	pad_button.visible = true

func _on_revive() -> void:
	if not visible:
		return
	visible = false
	var player := get_tree().get_first_node_in_group("player")
	if player != null:
		Checkpoint.respawn_world(player)
	get_tree().paused = false
