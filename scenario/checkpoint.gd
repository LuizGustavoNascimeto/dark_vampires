class_name Checkpoint
extends Area2D

static var active_point: Checkpoint

@onready var particles: GPUParticles2D = $Particles

var _player_near := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	particles.emitting = false

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	_player_near = true
	body.show_interaction("Descansar")

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	_player_near = false
	body.hide_interaction()

func _unhandled_input(event: InputEvent) -> void:
	if not _player_near or not event.is_action_pressed("interact"):
		return
	activate()
	get_viewport().set_input_as_handled()

func activate() -> void:
	if active_point != null and active_point != self:
		active_point.set_selected(false)
	active_point = self
	set_selected(true)

func set_selected(selected: bool) -> void:
	particles.emitting = selected

static func respawn_world(player: Node2D) -> void:
	if active_point == null:
		return
	player.global_position = active_point.global_position + Vector2(0, 28)
	if player.has_method("revive_at_checkpoint"):
		player.revive_at_checkpoint()
	for node in active_point.get_tree().get_nodes_in_group("respawns_on_death"):
		if node.process_mode == Node.PROCESS_MODE_DISABLED:
			continue
		if node.has_method("reset_to_spawn"):
			node.reset_to_spawn()
