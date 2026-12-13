extends Control

const KEY_E := preload("res://ui/teclas/tecla-e.png")
const KEY_A := preload("res://ui/teclas/tecla-a.png")

@onready var title_label: Label = $Panel/Margin/Box/Title
@onready var body_label: Label = $Panel/Margin/Box/Body
@onready var button: Button = $Panel/Margin/Box/ContinueRow/Continue
@onready var pad_button: TextureRect = $Panel/Margin/Box/ContinueRow/PadButton

var _action: Callable = Callable()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	button.focus_mode = Control.FOCUS_ALL
	button.pressed.connect(_on_continue)

func open(title: String, body: String, button_text: String, action: Callable) -> void:
	title_label.text = title
	body_label.text = body
	button.text = button_text
	_action = action
	visible = true
	_apply_key_icon(not Input.get_connected_joypads().is_empty())
	get_tree().paused = true
	_focus_button.call_deferred()

func _focus_button() -> void:
	if not visible:
		return
	var path := button.get_path()
	button.focus_neighbor_left = path
	button.focus_neighbor_right = path
	button.focus_neighbor_top = path
	button.focus_neighbor_bottom = path
	button.grab_focus()

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and abs(event.axis_value) >= 0.4):
		_apply_key_icon(true)
	elif event is InputEventKey or event is InputEventMouseButton:
		_apply_key_icon(false)
	if event.is_action_pressed("interact"):
		_on_continue()
		get_viewport().set_input_as_handled()

func _apply_key_icon(pad: bool) -> void:
	pad_button.texture = KEY_A if pad else KEY_E
	pad_button.visible = true

func _on_continue() -> void:
	if not visible:
		return
	visible = false
	var action := _action
	_action = Callable()
	if action.is_valid():
		action.call()
