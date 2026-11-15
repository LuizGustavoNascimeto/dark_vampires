extends Node

@export var initial_state: State
var current: State

func _ready() -> void:
	for s in get_children():
		s.actor = owner
		s.machine = self
	await owner.ready
	change_to(initial_state.name)

func _physics_process(delta: float) -> void:
	if current:
		current.physics_update(delta)

func change_to(state_name: String) -> void:
	if current:
		current.exit()
	current = get_node(state_name)
	current.enter()
