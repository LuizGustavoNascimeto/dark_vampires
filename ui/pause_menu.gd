extends Control

@onready var menu: VBoxContainer = $Panel/Margin/Menu
@onready var credits: VBoxContainer = $Panel/Margin/Credits
@onready var credits_button: Button = $Panel/Margin/Menu/CreditsButton
@onready var back: Button = $Panel/Margin/Credits/Back

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	credits_button.pressed.connect(_show_credits)
	back.pressed.connect(_show_menu)
	$Panel/Margin/Menu/Quit.pressed.connect(func() -> void: get_tree().quit())

func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	var death := get_tree().get_first_node_in_group("death_screen")
	if death and death.visible:
		get_viewport().set_input_as_handled()
		return
	var story := get_tree().get_first_node_in_group("story_panel")
	if story and story.visible:
		return
	var inventory := get_tree().get_first_node_in_group("inventory")
	if inventory and inventory.visible:
		return
	_toggle()
	get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event is InputEventJoypadButton or not event.is_action_pressed("interact"):
		return
	var focused := get_viewport().gui_get_focus_owner() as BaseButton
	if focused == null or focused.disabled or not focused.is_visible_in_tree():
		return
	focused.pressed.emit()
	get_viewport().set_input_as_handled()

func _toggle() -> void:
	visible = not visible
	get_tree().paused = visible
	if visible:
		_show_menu()

func _show_credits() -> void:
	menu.hide()
	credits.show()
	back.grab_focus.call_deferred()

func _show_menu() -> void:
	credits.hide()
	menu.show()
	credits_button.grab_focus.call_deferred()
