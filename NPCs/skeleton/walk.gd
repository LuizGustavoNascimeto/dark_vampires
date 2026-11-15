extends State

func enter() -> void:
	actor.play("walk")

func physics_update(_delta: float) -> void:
	var to_target: Vector2 = actor.to_target()
	var dist := to_target.length()

	if dist <= actor.attack_range:
		machine.change_to("Attack")
	elif dist > actor.detect_range:
		machine.change_to("Idle")
	else:
		actor.velocity = to_target.normalized() * actor.speed
		actor.face(to_target)
		actor.play("walk")
		actor.move_and_slide()
