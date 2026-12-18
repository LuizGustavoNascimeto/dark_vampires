extends State

func enter() -> void:
	actor.velocity = Vector2.ZERO
	actor.play("idle")

func physics_update(_delta: float) -> void:
	if not actor.can_move():
		return
	if actor.to_target().length() < actor.chase_range() and actor.sees_target():
		machine.change_to("Walk")
