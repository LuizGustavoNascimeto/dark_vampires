extends State

func enter() -> void:
	actor.velocity = Vector2.ZERO
	actor.play("idle")

func physics_update(_delta: float) -> void:
	if not actor.can_move():
		return
	if actor.to_target().length() < actor.detect_range:
		machine.change_to("Walk")
